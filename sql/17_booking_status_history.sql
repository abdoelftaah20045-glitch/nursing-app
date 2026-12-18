-- ============================================================================
-- 21 — تاريخ حالات الحجز
-- صف لكل تغيير حالة: من ماذا إلى ماذا، ومن فعلها، ومتى.
-- يُكتب من مُشغّل فقط، ولا يمكن تعديله أو حذفه.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.booking_status_history (
  id                bigint generated always as identity primary key,
  booking_id        uuid not null references public.bookings (id) on delete cascade,
  from_status       public.booking_status,
  to_status         public.booking_status not null,
  actor_profile_id  uuid,
  note              text check (note is null or char_length(note) <= 300),
  created_at        timestamptz not null default now()
);

create index if not exists booking_status_history_booking_idx
  on public.booking_status_history (booking_id, created_at);

create or replace function app_private.record_booking_status()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.booking_status_history (booking_id, from_status, to_status, actor_profile_id)
  values (
    new.id,
    case when tg_op = 'UPDATE' then old.status else null end,
    new.status,
    auth.uid()
  );
  return null;
end;
$$;

drop trigger if exists bookings_record_status on public.bookings;
create trigger bookings_record_status
  after insert or update of status on public.bookings
  for each row execute function app_private.record_booking_status();

alter table public.booking_status_history enable row level security;

drop policy if exists booking_status_history_select on public.booking_status_history;
create policy booking_status_history_select on public.booking_status_history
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
