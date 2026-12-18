-- ============================================================================
-- 22 — تتبّع موقع الحجز
-- نقاط موقع تُسجَّل أثناء الحجز (الممرض في الطريق، ثم أثناء الخدمة)، لتُستخدم
-- في شاشة التتبع في المراحل القادمة. لا تُسجَّل إلا للحجوزات المفعّلة للتتبع
-- وفي الحالات النشطة فقط.
-- لا يُخزَّن هنا أي شيء غير الإحداثيات والوقت: لا عناوين ولا أسماء.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.booking_tracking (
  id          bigint generated always as identity primary key,
  booking_id  uuid not null references public.bookings (id) on delete cascade,
  recorded_by uuid references public.profiles (id) on delete set null,
  latitude    double precision not null check (latitude between -90 and 90),
  longitude   double precision not null check (longitude between -180 and 180),
  accuracy_m  double precision check (accuracy_m is null or accuracy_m >= 0),
  heading_deg double precision check (heading_deg is null or (heading_deg >= 0 and heading_deg < 360)),
  speed_mps   double precision check (speed_mps is null or speed_mps >= 0),
  source      public.tracking_source not null default 'provider_device',
  recorded_at timestamptz not null default now()
);

create index if not exists booking_tracking_booking_idx
  on public.booking_tracking (booking_id, recorded_at desc);

create or replace function app_private.can_track_booking(p_booking uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.bookings b
    where b.id = p_booking
      and b.tracking_enabled
      and b.status in ('confirmed', 'in_progress')
      and (
        b.patient_id = auth.uid()
        or app_private.can_manage_provider(b.provider_id)
        or (b.institution_id is not null and app_private.is_staff_of(b.institution_id))
        or app_private.is_super_admin()
      )
  )
$$;

grant execute on function app_private.can_track_booking(uuid) to authenticated, service_role;

alter table public.booking_tracking enable row level security;

-- ---------------------------------------------------------------------------
-- من يقرأ نقاط التتبع؟
-- المريض صاحب الحجز، أو الممرض صاحب مقدّم الخدمة، أو موظف المؤسسة المعيَّن
-- على هذا الحجز تحديدًا (assigned_staff_profile_id)، أو المشرف العام.
-- وفقط أثناء حجز نشط (مؤكد أو جارٍ)، وبشرط أن الممرض شغّل مشاركة التتبع.
-- ---------------------------------------------------------------------------
create or replace function app_private.can_read_booking_tracking(p_booking uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.bookings b
    join public.providers p on p.id = b.provider_id
    where b.id = p_booking
      and b.tracking_enabled
      and b.status in ('confirmed', 'in_progress')
      and p.share_tracking
      and (
        b.patient_id = auth.uid()
        or app_private.owns_provider(b.provider_id)
        or coalesce(b.assigned_staff_profile_id = auth.uid(), false)
        or app_private.is_super_admin()
      )
  )
$$;

grant execute on function app_private.can_read_booking_tracking(uuid)
  to authenticated, service_role;

drop policy if exists booking_tracking_select on public.booking_tracking;
create policy booking_tracking_select on public.booking_tracking
  for select to authenticated
  using (app_private.can_read_booking_tracking(booking_id));

drop policy if exists booking_tracking_insert on public.booking_tracking;
create policy booking_tracking_insert on public.booking_tracking
  for insert to authenticated
  with check (
    recorded_by = auth.uid()
    and app_private.can_track_booking(booking_id)
    and exists (
      select 1 from public.providers p
      join public.bookings b2 on b2.provider_id = p.id
      where b2.id = booking_id and p.share_tracking
    )
    and exists (
      select 1 from public.bookings b
      where b.id = booking_id
        and (
          app_private.can_manage_provider(b.provider_id)
          or b.patient_id = auth.uid()
        )
    )
  );

-- ============================================================================
-- سياسة الاحتفاظ بنقاط التتبع
-- النقاط تُحذف بمجرد انتهاء الحجز (اكتمال أو إلغاء أو رفض أو عدم حضور)،
-- وأي بقايا تُحذف بعد 24 ساعة من الانتهاء عبر purge_booking_tracking().
-- ============================================================================
create or replace function app_private.purge_booking_tracking_on_end()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.status in ('completed', 'cancelled', 'declined', 'no_show')
     and new.status is distinct from old.status then
    delete from public.booking_tracking where booking_id = new.id;
  end if;
  return new;
end $$;

drop trigger if exists bookings_purge_tracking on public.bookings;
create trigger bookings_purge_tracking
  after update of status on public.bookings
  for each row execute function app_private.purge_booking_tracking_on_end();

-- حذف البقايا: أي نقطة لحجز منتهٍ منذ أكثر من 24 ساعة.
-- تُستدعى من مجدول (pg_cron أو Edge Function) أو يدويًا من المشرف العام.
create or replace function public.purge_booking_tracking()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_deleted integer;
begin
  if not (app_private.is_super_admin() or auth.role() = 'service_role') then
    raise exception 'حذف نقاط التتبع متاح للمشرف العام أو الخدمة فقط' using errcode = '42501';
  end if;

  delete from public.booking_tracking bt
  using public.bookings b
  where bt.booking_id = b.id
    and b.status in ('completed', 'cancelled', 'declined', 'no_show')
    and coalesce(b.completed_at, b.cancelled_at, b.updated_at) < now() - interval '24 hours';

  get diagnostics v_deleted = row_count;
  return v_deleted;
end $$;

comment on function public.purge_booking_tracking is
  'يحذف نقاط تتبع الحجوزات المنتهية بعد 24 ساعة. يُشغَّل دوريًا من مجدول.';

grant execute on function public.purge_booking_tracking() to authenticated, service_role;
