-- ============================================================================
-- 14 — الحجوزات
-- أربعة أنواع: فوري (الآن)، مجدول (تاريخ ووقت)، شيفت (ساعات عمل طويلة)،
-- متكرر (صف أب يحمل قاعدة التكرار، والتفاصيل تُولَّد كحجوزات مجدولة لاحقًا).
-- السعر والعمولة يُنسخان من قاعدة البيانات لحظة الحجز: التطبيق لا يرسل سعرًا.
-- لا يمكن تعديل أطراف الحجز أو سعره بعد إنشائه؛ فقط الحالة تتغيّر وفق مسار مسموح.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.bookings (
  id                   uuid primary key default gen_random_uuid(),
  booking_number       text not null unique,
  patient_id           uuid not null references public.profiles (id) on delete restrict,
  provider_id          uuid not null references public.providers (id) on delete restrict,
  provider_service_id  uuid not null references public.provider_services (id) on delete restrict,
  institution_id       uuid references public.institutions (id) on delete set null,
  booking_type         public.booking_type not null,
  status               public.booking_status not null default 'requested',
  scheduled_start      timestamptz,
  scheduled_end        timestamptz,
  timezone             text not null default 'Africa/Cairo',
  recurrence_rule      text check (recurrence_rule is null or char_length(recurrence_rule) <= 500),
  parent_booking_id    uuid references public.bookings (id) on delete cascade,
  price_minor          bigint not null default 0 check (price_minor >= 0),
  currency             char(3) not null default 'EGP',
  commission_rate_bps  integer not null default 0 check (commission_rate_bps between 0 and 10000),
  commission_fixed_minor bigint not null default 0 check (commission_fixed_minor >= 0),
  duration_minutes     integer check (duration_minutes is null or duration_minutes between 15 and 1440),
  service_location     public.service_location not null default 'home',
  -- نسخة عنوان وقت الحجز: لا يتغيّر لو عدّل المريض عنوانه لاحقًا
  patient_address_line text check (patient_address_line is null or char_length(patient_address_line) <= 300),
  patient_city         text check (patient_city is null or char_length(patient_city) <= 120),
  location_lat         double precision check (location_lat is null or location_lat between -90 and 90),
  location_lng         double precision check (location_lng is null or location_lng between -180 and 180),
  -- المستلزمات: من يوفّرها، وهل طُلب من المريض تجهيزها
  supplies_required    text[] not null default '{}'::text[],
  supplies_provided_by text not null default 'patient' check (supplies_provided_by in ('patient', 'provider')),
  tracking_enabled     boolean not null default false,
  confirmed_at         timestamptz,
  started_at           timestamptz,
  completed_at         timestamptz,
  cancelled_at         timestamptz,
  patient_notes        text check (patient_notes is null or char_length(patient_notes) <= 1000),
  cancelled_by         uuid references public.profiles (id) on delete set null,
  cancel_reason        text check (cancel_reason is null or char_length(cancel_reason) <= 300),
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now(),
  constraint bookings_time_check check (
    booking_type = 'immediate'
    or (scheduled_start is not null and scheduled_end is not null and scheduled_end > scheduled_start)
  ),
  constraint bookings_recurrence_check check (
    (booking_type = 'recurring' and recurrence_rule is not null and parent_booking_id is null)
    or (booking_type <> 'recurring' and recurrence_rule is null)
  )
);

-- موظف المؤسسة المسؤول عن هذا الحجز تحديدًا. من دونه لا يرى الطاقم بيانات
-- المريض الطبية ولا نقاط التتبع، ولو كان يعمل في نفس المؤسسة.
do $$
begin
  if not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'bookings'
      and column_name = 'assigned_staff_profile_id'
  ) then
    alter table public.bookings
      add column assigned_staff_profile_id uuid references public.profiles (id) on delete set null;
  end if;
end $$;

comment on table public.bookings is
  'الحجز. institution_id والسعر والعمولة تُملأ من قاعدة البيانات في المُشغّل، لا من التطبيق. '
  'العنوان والإحداثيات نسخة وقت الحجز. التفصيل المالي الثابت في booking_financials.';

create index if not exists bookings_patient_idx on public.bookings (patient_id, created_at desc);
create index if not exists bookings_provider_idx on public.bookings (provider_id, scheduled_start desc);
create index if not exists bookings_institution_idx on public.bookings (institution_id, created_at desc);
create index if not exists bookings_parent_idx on public.bookings (parent_booking_id) where parent_booking_id is not null;

drop trigger if exists bookings_set_updated_at on public.bookings;
create trigger bookings_set_updated_at
  before update on public.bookings
  for each row execute function app_private.set_updated_at();

-- ---------------------------------------------------------------------------
-- تجهيز الحجز: تحقّق من العلاقة، ونسخ السعر والعمولة والمؤسسة من الجداول
-- ---------------------------------------------------------------------------
create or replace function app_private.prepare_booking()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_provider   public.providers%rowtype;
  v_service    public.services%rowtype;
  v_amount     bigint;
  v_currency   char(3);
  v_rate       integer;
  v_fixed      bigint;
  v_duration   integer;
begin
  select * into v_provider from public.providers p where p.id = new.provider_id;
  if not found then
    raise exception 'مقدّم الخدمة غير موجود' using errcode = '23503';
  end if;

  if not exists (
    select 1 from public.provider_services ps
    where ps.id = new.provider_service_id and ps.provider_id = new.provider_id
  ) then
    raise exception 'الخدمة لا تنتمي إلى مقدّم الخدمة هذا' using errcode = '23514';
  end if;

  if not app_private.provider_service_is_bookable(new.provider_service_id) then
    raise exception 'هذه الخدمة غير متاحة للحجز حاليًا' using errcode = '23514';
  end if;

  if v_provider.profile_id is not null and v_provider.profile_id = new.patient_id then
    raise exception 'لا يمكن الحجز مع نفسك' using errcode = '23514';
  end if;

  select s.* into v_service
  from public.services s
  join public.provider_services ps on ps.service_id = s.id
  where ps.id = new.provider_service_id;

  select pp.amount_minor, pp.currency into v_amount, v_currency
  from public.provider_pricing pp
  where pp.provider_service_id = new.provider_service_id and pp.effective_to is null;

  if v_amount is null then
    raise exception 'لا يوجد سعر محدد لهذه الخدمة' using errcode = '23514';
  end if;

  -- العمولة من قاعدة متغيرة (اتفاق خاص > مؤسسة > نوع مقدّم الخدمة > المنصة)،
  -- وبلا قاعدة تبقى صفرًا. الحلّ نفسه مستخدم في شاشة الإدارة عبر preview_commission.
  select rc.rate_bps, rc.fixed_fee_minor into v_rate, v_fixed
  from app_private.resolve_commission(
    new.provider_id, v_provider.institution_id, v_service.category_id, now()
  ) rc;

  new.institution_id := v_provider.institution_id;
  new.price_minor := v_amount;
  new.currency := v_currency;
  new.commission_rate_bps := coalesce(v_rate, 0);
  new.commission_fixed_minor := coalesce(v_fixed, 0);

  if new.booking_number is null or btrim(new.booking_number) = '' then
    new.booking_number := 'BK-' || to_char(now(), 'YYMMDD') || '-' ||
      upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8));
  end if;

  new.duration_minutes := coalesce(
    new.duration_minutes,
    greatest(15, (extract(epoch from (new.scheduled_end - new.scheduled_start)) / 60)::int),
    v_service.default_duration_minutes,
    60
  );
  new.supplies_required := coalesce(nullif(new.supplies_required, '{}'::text[]), v_service.supplies_required);
  new.service_location := coalesce(new.service_location, 'home');

  if new.booking_type = 'immediate' then
    v_duration := coalesce(v_service.default_duration_minutes, 60);
    new.scheduled_start := coalesce(new.scheduled_start, now());
    new.scheduled_end := coalesce(new.scheduled_end, new.scheduled_start + make_interval(mins => v_duration));
  end if;

  if new.booking_type <> 'recurring' and new.parent_booking_id is not null then
    if not exists (
      select 1 from public.bookings b
      where b.id = new.parent_booking_id
        and b.booking_type = 'recurring'
        and b.patient_id = new.patient_id
        and b.provider_id = new.provider_id
    ) then
      raise exception 'الحجز الأب غير صالح للتكرار' using errcode = '23514';
    end if;
  end if;

  if new.status <> 'requested' then
    raise exception 'الحجز يُنشأ بحالة requested فقط؛ التأكيد خطوة منفصلة' using errcode = '42501';
  end if;

  return new;
end;
$$;

drop trigger if exists bookings_prepare on public.bookings;
create trigger bookings_prepare
  before insert on public.bookings
  for each row execute function app_private.prepare_booking();

-- ---------------------------------------------------------------------------
-- حماية التعديل: أطراف وسعر ثابتة، والحالة تتحرك في مسار محدد
-- ---------------------------------------------------------------------------
create or replace function app_private.guard_booking_update()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_patient_side boolean := (auth.uid() = old.patient_id);
  v_provider_side boolean := app_private.can_manage_provider(old.provider_id)
    or (old.institution_id is not null and app_private.is_staff_of(old.institution_id));
  v_allowed boolean := false;
begin
  if new.patient_id <> old.patient_id
     or new.provider_id <> old.provider_id
     or new.provider_service_id <> old.provider_service_id
     or new.institution_id is distinct from old.institution_id
     or new.price_minor <> old.price_minor
     or new.currency <> old.currency
     or new.commission_rate_bps <> old.commission_rate_bps
     or new.commission_fixed_minor <> old.commission_fixed_minor
     or new.booking_type <> old.booking_type
     or new.booking_number <> old.booking_number
     or new.parent_booking_id is distinct from old.parent_booking_id then
    raise exception 'لا يمكن تعديل أطراف الحجز أو سعره أو نوعه بعد إنشائه' using errcode = '42501';
  end if;

  -- الإسناد لموظف مؤسسة: لازم يكون موظفًا نشطًا في نفس مؤسسة الحجز.
  if new.assigned_staff_profile_id is distinct from old.assigned_staff_profile_id
     and new.assigned_staff_profile_id is not null then
    if not exists (
      select 1 from public.institution_staff st
      where st.institution_id = old.institution_id
        and st.profile_id = new.assigned_staff_profile_id
        and st.is_active
    ) then
      raise exception 'الإسناد يكون لموظف نشط في نفس مؤسسة الحجز' using errcode = '42501';
    end if;
  end if;

  if new.status = old.status then
    return new;
  end if;

  if app_private.is_super_admin() then
    return new;
  end if;

  case old.status
    when 'requested' then
      v_allowed := new.status in ('confirmed', 'declined', 'cancelled');
    when 'confirmed' then
      v_allowed := new.status in ('in_progress', 'cancelled', 'no_show');
    when 'in_progress' then
      v_allowed := new.status in ('completed', 'cancelled');
    else
      v_allowed := false;
  end case;

  if not v_allowed then
    raise exception 'تغيير الحالة من % إلى % غير مسموح', old.status, new.status using errcode = '42501';
  end if;

  if v_patient_side then
    if new.status <> 'cancelled' then
      raise exception 'المريض يستطيع إلغاء الحجز فقط' using errcode = '42501';
    end if;
  elsif not v_provider_side then
    raise exception 'لا تملك صلاحية على هذا الحجز' using errcode = '42501';
  end if;

  if new.status = 'cancelled' then
    new.cancelled_by := auth.uid();
    new.cancelled_at := now();
  elsif new.status = 'confirmed' then
    new.confirmed_at := now();
  elsif new.status = 'in_progress' then
    new.started_at := now();
  elsif new.status = 'completed' then
    new.completed_at := now();
  end if;

  return new;
end;
$$;

drop trigger if exists bookings_guard_update on public.bookings;
create trigger bookings_guard_update
  before update on public.bookings
  for each row execute function app_private.guard_booking_update();

-- ---------------------------------------------------------------------------
-- هل هذا المستخدم طرف في حجز معيّن؟ (لعرض ملف الطرف الآخر فقط)
-- ---------------------------------------------------------------------------
create or replace function app_private.is_booking_counterpart(p_profile uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.bookings b
    join public.providers pr on pr.id = b.provider_id
    where (b.patient_id = auth.uid() and pr.profile_id = p_profile)
       or (b.patient_id = p_profile and pr.profile_id = auth.uid())
  )
$$;

grant execute on function app_private.is_booking_counterpart(uuid) to authenticated, service_role;

drop policy if exists profiles_select_booking_counterpart on public.profiles;
create policy profiles_select_booking_counterpart on public.profiles
  for select to authenticated
  using (app_private.is_booking_counterpart(id));

-- ---------------------------------------------------------------------------
-- RLS
-- ---------------------------------------------------------------------------
alter table public.bookings enable row level security;

drop policy if exists bookings_select on public.bookings;
create policy bookings_select on public.bookings
  for select to authenticated
  using (
    patient_id = auth.uid()
    or app_private.can_manage_provider(provider_id)
    or (institution_id is not null and app_private.is_staff_of(institution_id))
    or app_private.is_super_admin()
  );

drop policy if exists bookings_insert on public.bookings;
create policy bookings_insert on public.bookings
  for insert to authenticated
  with check (
    patient_id = auth.uid()
    and status = 'requested'
  );

drop policy if exists bookings_update on public.bookings;
create policy bookings_update on public.bookings
  for update to authenticated
  using (
    patient_id = auth.uid()
    or app_private.can_manage_provider(provider_id)
    or (institution_id is not null and app_private.is_staff_of(institution_id))
    or app_private.is_super_admin()
  )
  with check (
    patient_id = auth.uid()
    or app_private.can_manage_provider(provider_id)
    or (institution_id is not null and app_private.is_staff_of(institution_id))
    or app_private.is_super_admin()
  );

drop policy if exists bookings_delete on public.bookings;
create policy bookings_delete on public.bookings
  for delete to authenticated
  using (app_private.is_super_admin());
