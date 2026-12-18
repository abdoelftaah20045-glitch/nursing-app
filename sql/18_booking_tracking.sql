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

drop policy if exists booking_tracking_select on public.booking_tracking;
create policy booking_tracking_select on public.booking_tracking
  for select to authenticated
  using (
    exists (
      select 1 from public.bookings b
      where b.id = booking_id
        and (
          b.patient_id = auth.uid()
          or app_private.can_manage_provider(b.provider_id)
          or (b.institution_id is not null and app_private.is_staff_of(b.institution_id))
          or app_private.is_super_admin()
        )
    )
  );

drop policy if exists booking_tracking_insert on public.booking_tracking;
create policy booking_tracking_insert on public.booking_tracking
  for insert to authenticated
  with check (
    recorded_by = auth.uid()
    and app_private.can_track_booking(booking_id)
    and exists (
      select 1 from public.bookings b
      where b.id = booking_id
        and (
          app_private.can_manage_provider(b.provider_id)
          or b.patient_id = auth.uid()
        )
    )
  );
