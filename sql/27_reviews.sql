-- ============================================================================
-- 27 — التقييمات والمراجعات
-- تقييم واحد لكل حجز، وبعد اكتمال الخدمة فقط. المريض يكتب، والممرض يرى
-- تقييماته، والمراجعة (إخفاء/إظهار) للمشرف العام.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.reviews (
  id           uuid primary key default gen_random_uuid(),
  booking_id   uuid not null unique references public.bookings (id) on delete cascade,
  patient_id   uuid not null references public.profiles (id) on delete cascade,
  provider_id  uuid not null references public.providers (id) on delete cascade,
  rating       smallint not null check (rating between 1 and 5),
  comment      text check (comment is null or char_length(comment) <= 2000),
  status       public.review_status not null default 'published',
  moderated_by uuid references public.profiles (id) on delete set null,
  moderated_at timestamptz,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

create index if not exists reviews_provider_idx on public.reviews (provider_id, created_at desc);

drop trigger if exists reviews_set_updated_at on public.reviews;
create trigger reviews_set_updated_at
  before update on public.reviews
  for each row execute function app_private.set_updated_at();

create or replace function app_private.prepare_review()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_booking public.bookings%rowtype;
begin
  select * into v_booking from public.bookings b where b.id = new.booking_id;
  if not found then
    raise exception 'الحجز غير موجود' using errcode = '23503';
  end if;
  if v_booking.patient_id <> auth.uid() then
    raise exception 'التقييم من صاحب الحجز فقط' using errcode = '42501';
  end if;
  if v_booking.status <> 'completed' then
    raise exception 'لا يمكن التقييم قبل اكتمال الخدمة' using errcode = '23514';
  end if;

  new.patient_id := v_booking.patient_id;
  new.provider_id := v_booking.provider_id;

  if tg_op = 'INSERT' then
    new.status := 'published';
    return new;
  end if;

  if new.booking_id <> old.booking_id or new.patient_id <> old.patient_id or new.provider_id <> old.provider_id then
    raise exception 'لا يمكن تغيير صاحب التقييم أو مقدّم الخدمة' using errcode = '42501';
  end if;

  if new.status <> old.status and not app_private.is_super_admin() then
    raise exception 'مراجعة التقييم تحتاج صلاحية' using errcode = '42501';
  end if;

  if new.status <> old.status then
    new.moderated_at := now();
    new.moderated_by := auth.uid();
  end if;

  return new;
end;
$$;

drop trigger if exists reviews_prepare on public.reviews;
create trigger reviews_prepare
  before insert or update on public.reviews
  for each row execute function app_private.prepare_review();

alter table public.reviews enable row level security;

drop policy if exists reviews_select on public.reviews;
create policy reviews_select on public.reviews
  for select to authenticated
  using (
    status = 'published'
    or patient_id = auth.uid()
    or app_private.can_manage_provider(provider_id)
    or app_private.is_super_admin()
  );

drop policy if exists reviews_insert on public.reviews;
create policy reviews_insert on public.reviews
  for insert to authenticated
  with check (patient_id = auth.uid());

drop policy if exists reviews_update on public.reviews;
create policy reviews_update on public.reviews
  for update to authenticated
  using (app_private.is_super_admin())
  with check (app_private.is_super_admin());
