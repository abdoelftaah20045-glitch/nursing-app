-- ============================================================================
-- 26 — الشكاوى وطلبات المساعدة
-- يفتحها أي مستخدم، وتُدار من موظفي المؤسسة المعنية أو المشرف العام.
-- مرتبطة اختياريًا بحجز أو مؤسسة أو مستخدم آخر (شكوى على ممرض مثلًا).
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.complaints (
  id                 uuid primary key default gen_random_uuid(),
  opened_by          uuid not null references public.profiles (id) on delete cascade,
  against_profile_id uuid references public.profiles (id) on delete set null,
  booking_id         uuid references public.bookings (id) on delete set null,
  institution_id     uuid references public.institutions (id) on delete set null,
  category           public.complaint_category not null,
  status             public.complaint_status not null default 'open',
  subject            text not null check (char_length(btrim(subject)) between 3 and 200),
  description        text not null check (char_length(btrim(description)) between 10 and 4000),
  resolution_note    text check (resolution_note is null or char_length(resolution_note) <= 2000),
  resolved_by        uuid references public.profiles (id) on delete set null,
  resolved_at        timestamptz,
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now()
);

create index if not exists complaints_status_idx on public.complaints (status, created_at desc);
create index if not exists complaints_institution_idx on public.complaints (institution_id) where institution_id is not null;
create index if not exists complaints_opened_by_idx on public.complaints (opened_by);

drop trigger if exists complaints_set_updated_at on public.complaints;
create trigger complaints_set_updated_at
  before update on public.complaints
  for each row execute function app_private.set_updated_at();

-- عند ربط الشكوى بحجز، تُشتق المؤسسة من الحجز تلقائيًا.
create or replace function app_private.prepare_complaint()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_booking public.bookings%rowtype;
begin
  if new.booking_id is not null then
    select * into v_booking from public.bookings b where b.id = new.booking_id;
    if not found then
      raise exception 'الحجز غير موجود' using errcode = '23503';
    end if;
    if v_booking.patient_id <> new.opened_by
       and not app_private.can_manage_provider(v_booking.provider_id) then
      raise exception 'لا يمكنك فتح شكوى على حجز لست طرفًا فيه' using errcode = '42501';
    end if;
    new.institution_id := coalesce(new.institution_id, v_booking.institution_id);
    -- الشكوى تُوجَّه إلى الشخص المسؤول: صاحب مقدّم الخدمة إن كان ممرضًا مستقلًا
    new.against_profile_id := coalesce(
      new.against_profile_id,
      (select p.profile_id from public.providers p where p.id = v_booking.provider_id)
    );
  end if;

  if tg_op = 'INSERT' then
    new.status := 'open';
    return new;
  end if;

  if new.opened_by <> old.opened_by
     or new.booking_id is distinct from old.booking_id
     or new.category <> old.category then
    raise exception 'لا يمكن تغيير صاحب الشكوى أو موضوعها' using errcode = '42501';
  end if;

  if new.status <> old.status or new.resolution_note is distinct from old.resolution_note then
    if not (app_private.is_super_admin()
            or (old.institution_id is not null and app_private.is_staff_of(old.institution_id))) then
      raise exception 'تحديث حالة الشكوى يحتاج صلاحية' using errcode = '42501';
    end if;
    if new.status in ('resolved', 'closed') then
      new.resolved_at := now();
      new.resolved_by := auth.uid();
    end if;
  end if;

  return new;
end;
$$;

drop trigger if exists complaints_prepare on public.complaints;
create trigger complaints_prepare
  before insert or update on public.complaints
  for each row execute function app_private.prepare_complaint();

alter table public.complaints enable row level security;

drop policy if exists complaints_select on public.complaints;
create policy complaints_select on public.complaints
  for select to authenticated
  using (
    opened_by = auth.uid()
    or app_private.is_super_admin()
    or (institution_id is not null and app_private.is_staff_of(institution_id))
  );

drop policy if exists complaints_insert on public.complaints;
create policy complaints_insert on public.complaints
  for insert to authenticated
  with check (opened_by = auth.uid());

drop policy if exists complaints_update on public.complaints;
create policy complaints_update on public.complaints
  for update to authenticated
  using (
    app_private.is_super_admin()
    or (institution_id is not null and app_private.is_staff_of(institution_id))
  )
  with check (
    app_private.is_super_admin()
    or (institution_id is not null and app_private.is_staff_of(institution_id))
  );
