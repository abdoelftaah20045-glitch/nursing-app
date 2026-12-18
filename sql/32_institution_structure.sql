-- ============================================================================
-- 32 — هيكل المؤسسة (المرحلة 8)
-- الفروع، الأقسام، الطاقم، الورديات، وطلبات الخدمة.
-- كل صف يحمل institution_id، وهذا هو أساس العزل: موظف مؤسسة لا يرى صفوف غيرها.
-- الدوال العامة (register_institution / institution_add_staff / ...) تعمل
-- بصلاحية definer بعد فحص الصلاحية داخلها، فلا يحتاج التطبيق صلاحيات جدول واسعة.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

do $$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'service_request_status' and n.nspname = 'public') then
    create type public.service_request_status as enum
      ('new', 'assigned', 'scheduled', 'completed', 'cancelled');
  end if;
end $$;

-- ------------------------------ الفروع --------------------------------------
create table if not exists public.institution_branches (
  id             uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions (id) on delete cascade,
  name           text not null check (char_length(btrim(name)) between 2 and 120),
  address_line   text check (address_line is null or char_length(address_line) <= 300),
  city           text check (city is null or char_length(city) <= 80),
  phone          text check (phone is null or phone ~ '^\+[1-9][0-9]{7,14}$'),
  is_active      boolean not null default true,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);

create unique index if not exists institution_branches_key
  on public.institution_branches (institution_id, lower(btrim(name)));

comment on table public.institution_branches is
  'فروع المؤسسة. الحجز والوردية قد يُربطان بفرع محدد.';

drop trigger if exists institution_branches_set_updated_at on public.institution_branches;
create trigger institution_branches_set_updated_at
  before update on public.institution_branches
  for each row execute function app_private.set_updated_at();

-- ------------------------------ الأقسام -------------------------------------
create table if not exists public.institution_departments (
  id             uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions (id) on delete cascade,
  branch_id      uuid references public.institution_branches (id) on delete set null,
  name           text not null check (char_length(btrim(name)) between 2 and 120),
  description    text check (description is null or char_length(description) <= 500),
  is_active      boolean not null default true,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);

create unique index if not exists institution_departments_key
  on public.institution_departments (institution_id, lower(btrim(name)));

drop trigger if exists institution_departments_set_updated_at on public.institution_departments;
create trigger institution_departments_set_updated_at
  before update on public.institution_departments
  for each row execute function app_private.set_updated_at();

-- ------------------------------ الطاقم --------------------------------------
create table if not exists public.institution_staff (
  id             uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions (id) on delete cascade,
  profile_id     uuid not null references public.profiles (id) on delete cascade,
  title          text check (title is null or char_length(btrim(title)) <= 80),
  branch_id      uuid references public.institution_branches (id) on delete set null,
  department_id  uuid references public.institution_departments (id) on delete set null,
  is_active      boolean not null default true,
  joined_at      timestamptz not null default now(),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);

create unique index if not exists institution_staff_key
  on public.institution_staff (institution_id, profile_id);

comment on table public.institution_staff is
  'طاقم المؤسسة. الدور نفسه في user_roles، وهنا المسمّى الوظيفي والفرع والقسم.';

drop trigger if exists institution_staff_set_updated_at on public.institution_staff;
create trigger institution_staff_set_updated_at
  before update on public.institution_staff
  for each row execute function app_private.set_updated_at();

-- ------------------------------ الورديات ------------------------------------
create table if not exists public.institution_shifts (
  id             uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions (id) on delete cascade,
  profile_id     uuid not null references public.profiles (id) on delete cascade,
  branch_id      uuid references public.institution_branches (id) on delete set null,
  starts_at      timestamptz not null,
  ends_at        timestamptz not null,
  note           text check (note is null or char_length(note) <= 200),
  is_cancelled   boolean not null default false,
  created_by     uuid references public.profiles (id) on delete set null,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  constraint institution_shifts_window_check check (ends_at > starts_at)
);

create index if not exists institution_shifts_institution_idx
  on public.institution_shifts (institution_id, starts_at);
create index if not exists institution_shifts_profile_idx
  on public.institution_shifts (profile_id, starts_at);

drop trigger if exists institution_shifts_set_updated_at on public.institution_shifts;
create trigger institution_shifts_set_updated_at
  before update on public.institution_shifts
  for each row execute function app_private.set_updated_at();

-- -------------------------- ممرضو المؤسسة ----------------------------------
-- الإسناد في جدول مستقل، لا بتعديل providers: هوية مقدّم الخدمة لا تتغيّر بعد إنشائه.
create table if not exists public.institution_nurses (
  id             uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions (id) on delete cascade,
  provider_id    uuid not null references public.providers (id) on delete cascade,
  is_active      boolean not null default true,
  assigned_by    uuid references public.profiles (id) on delete set null,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);

create unique index if not exists institution_nurses_key
  on public.institution_nurses (institution_id, provider_id);

comment on table public.institution_nurses is
  'الممرضون التابعون لمؤسسة. قد يتبع الممرض أكثر من مؤسسة، ويبقى ملفه الشخصي واحدًا.';

drop trigger if exists institution_nurses_set_updated_at on public.institution_nurses;
create trigger institution_nurses_set_updated_at
  before update on public.institution_nurses
  for each row execute function app_private.set_updated_at();

-- --------------------------- طلبات الخدمة -----------------------------------
create table if not exists public.institution_service_requests (
  id                   uuid primary key default gen_random_uuid(),
  institution_id       uuid not null references public.institutions (id) on delete cascade,
  patient_profile_id   uuid not null references public.profiles (id) on delete cascade,
  service_id           uuid references public.services (id) on delete set null,
  branch_id            uuid references public.institution_branches (id) on delete set null,
  preferred_at         timestamptz,
  address_line         text check (address_line is null or char_length(address_line) <= 300),
  notes                text check (notes is null or char_length(notes) <= 500),
  status               public.service_request_status not null default 'new',
  assigned_provider_id uuid references public.providers (id) on delete set null,
  booking_id           uuid references public.bookings (id) on delete set null,
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now()
);

create index if not exists institution_service_requests_institution_idx
  on public.institution_service_requests (institution_id, created_at desc);
create index if not exists institution_service_requests_patient_idx
  on public.institution_service_requests (patient_profile_id, created_at desc);

comment on table public.institution_service_requests is
  'طلب خدمة يرسله المريض إلى مؤسسة، ثم تُسنِد المؤسسة ممرضًا له.';

drop trigger if exists institution_service_requests_set_updated_at on public.institution_service_requests;
create trigger institution_service_requests_set_updated_at
  before update on public.institution_service_requests
  for each row execute function app_private.set_updated_at();

-- ============================================================================
-- سياسات العزل
-- ============================================================================
alter table public.institution_branches enable row level security;
alter table public.institution_departments enable row level security;
alter table public.institution_staff enable row level security;
alter table public.institution_shifts enable row level security;
alter table public.institution_nurses enable row level security;
alter table public.institution_service_requests enable row level security;

-- الفروع
drop policy if exists institution_branches_select on public.institution_branches;
create policy institution_branches_select on public.institution_branches
  for select to authenticated
  using (app_private.is_super_admin() or app_private.is_member_of(institution_id));

drop policy if exists institution_branches_write on public.institution_branches;
create policy institution_branches_write on public.institution_branches
  for all to authenticated
  using (app_private.manages_institution(institution_id))
  with check (app_private.manages_institution(institution_id));

-- الأقسام
drop policy if exists institution_departments_select on public.institution_departments;
create policy institution_departments_select on public.institution_departments
  for select to authenticated
  using (app_private.is_super_admin() or app_private.is_member_of(institution_id));

drop policy if exists institution_departments_write on public.institution_departments;
create policy institution_departments_write on public.institution_departments
  for all to authenticated
  using (app_private.manages_institution(institution_id))
  with check (app_private.manages_institution(institution_id));

-- الطاقم: العضو يرى نفسه، والموظف يرى بقية الطاقم في مؤسسته فقط.
drop policy if exists institution_staff_select on public.institution_staff;
create policy institution_staff_select on public.institution_staff
  for select to authenticated
  using (
    app_private.is_super_admin()
    or profile_id = auth.uid()
    or app_private.is_member_of(institution_id)
  );

drop policy if exists institution_staff_write on public.institution_staff;
create policy institution_staff_write on public.institution_staff
  for all to authenticated
  using (app_private.manages_institution(institution_id))
  with check (app_private.manages_institution(institution_id));

-- الورديات: الطاقم يرى ورديات المؤسسة، والعضو يرى وردياته.
drop policy if exists institution_shifts_select on public.institution_shifts;
create policy institution_shifts_select on public.institution_shifts
  for select to authenticated
  using (
    app_private.is_super_admin()
    or profile_id = auth.uid()
    or app_private.is_staff_of(institution_id)
  );

drop policy if exists institution_shifts_write on public.institution_shifts;
create policy institution_shifts_write on public.institution_shifts
  for all to authenticated
  using (app_private.manages_institution(institution_id))
  with check (app_private.manages_institution(institution_id));

-- ممرضو المؤسسة: الطاقم يرى ممرضي مؤسسته، والممرض يرى إسناداته.
drop policy if exists institution_nurses_select on public.institution_nurses;
create policy institution_nurses_select on public.institution_nurses
  for select to authenticated
  using (
    app_private.is_super_admin()
    or app_private.is_member_of(institution_id)
    or exists (
      select 1 from public.providers p
      where p.id = provider_id and p.profile_id = auth.uid()
    )
  );

drop policy if exists institution_nurses_write on public.institution_nurses;
create policy institution_nurses_write on public.institution_nurses
  for all to authenticated
  using (app_private.manages_institution(institution_id))
  with check (app_private.manages_institution(institution_id));

-- طلبات الخدمة: المريض يرى طلباته، والطاقم يرى طلبات مؤسسته.
drop policy if exists institution_service_requests_select on public.institution_service_requests;
create policy institution_service_requests_select on public.institution_service_requests
  for select to authenticated
  using (
    app_private.is_super_admin()
    or patient_profile_id = auth.uid()
    or app_private.is_member_of(institution_id)
  );

drop policy if exists institution_service_requests_insert on public.institution_service_requests;
create policy institution_service_requests_insert on public.institution_service_requests
  for insert to authenticated
  with check (patient_profile_id = auth.uid() and status = 'new');

drop policy if exists institution_service_requests_update on public.institution_service_requests;
create policy institution_service_requests_update on public.institution_service_requests
  for update to authenticated
  using (
    app_private.manages_institution(institution_id)
    or (patient_profile_id = auth.uid() and status in ('new', 'assigned'))
  )
  with check (
    app_private.manages_institution(institution_id)
    or (patient_profile_id = auth.uid() and status = 'cancelled')
  );

-- ============================================================================
-- الدوال العامة التي يستدعيها التطبيق
-- ============================================================================

-- تسجيل مؤسسة جديدة: ينشئ المؤسسة ودور الطاقم والطاقم نفسه ومقدّم الخدمة.
create or replace function public.register_institution(
  p_name          text,
  p_type          public.institution_type,
  p_contact_email text default null,
  p_contact_phone text default null,
  p_address_line  text default null,
  p_city          text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid  uuid := auth.uid();
  v_role public.user_role;
  v_id   uuid;
begin
  if v_uid is null then
    raise exception 'تسجيل المؤسسة يتطلب حسابًا مسجلًا' using errcode = '28000';
  end if;

  v_role := case p_type
    when 'agency' then 'agency_staff'::public.user_role
    else 'hospital_staff'::public.user_role
  end;

  insert into public.institutions (name, type, status, contact_email, contact_phone, address_line, city, created_by)
  values (btrim(p_name), p_type, 'pending', p_contact_email, p_contact_phone, p_address_line, p_city, v_uid)
  returning id into v_id;

  insert into public.user_roles (profile_id, role, institution_id)
  values (v_uid, v_role, v_id);

  insert into public.institution_staff (institution_id, profile_id, title)
  values (v_id, v_uid, 'owner');

  insert into public.providers (kind, institution_id, display_name, status)
  values ('institution', v_id, btrim(p_name), 'draft');

  return v_id;
end $$;

comment on function public.register_institution is
  'ينشئ مؤسسة بحالة pending ويربط حساب المستخدم بها كأول موظف.';

-- إضافة موظف بالبريد: يبحث عن الحساب ثم يمنحه الدور ويضيفه للطاقم.
create or replace function public.institution_add_staff(
  p_institution uuid,
  p_email       text,
  p_role        public.user_role,
  p_title       text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_profile uuid;
begin
  if not app_private.manages_institution(p_institution) then
    raise exception 'لا تملك صلاحية إدارة طاقم هذه المؤسسة' using errcode = '42501';
  end if;
  if p_role not in ('agency_staff', 'hospital_staff') then
    raise exception 'الدور المسموح هنا هو دور طاقم فقط' using errcode = '22023';
  end if;

  select p.id into v_profile
  from public.profiles p
  join auth.users u on u.id = p.id
  where lower(u.email) = lower(btrim(p_email));

  if v_profile is null then
    raise exception 'لا يوجد حساب مسجّل بهذا البريد' using errcode = 'P0002';
  end if;

  insert into public.user_roles (profile_id, role, institution_id, granted_by)
  values (v_profile, p_role, p_institution, auth.uid())
  on conflict do nothing;

  insert into public.institution_staff (institution_id, profile_id, title)
  values (p_institution, v_profile, nullif(btrim(coalesce(p_title, '')), ''))
  on conflict (institution_id, profile_id)
  do update set title = coalesce(excluded.title, public.institution_staff.title),
                is_active = true;

  return v_profile;
end $$;

comment on function public.institution_add_staff is
  'يضيف موظفًا لمؤسسة بمعرّف بريده، ويمنحه الدور في user_roles.';

-- إزالة موظف: لا يمكن إزالة آخر موظف في المؤسسة.
create or replace function public.institution_remove_staff(
  p_institution uuid,
  p_profile     uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_remaining integer;
begin
  if not app_private.manages_institution(p_institution) then
    raise exception 'لا تملك صلاحية إدارة طاقم هذه المؤسسة' using errcode = '42501';
  end if;

  select count(*) into v_remaining
  from public.institution_staff s
  where s.institution_id = p_institution and s.profile_id <> p_profile;

  if v_remaining = 0 then
    raise exception 'لا يمكن إزالة آخر موظف في المؤسسة' using errcode = '23514';
  end if;

  delete from public.institution_staff
  where institution_id = p_institution and profile_id = p_profile;

  delete from public.user_roles
  where institution_id = p_institution
    and profile_id = p_profile
    and role in ('agency_staff', 'hospital_staff');
end $$;

-- إسناد ممرض إلى المؤسسة (يصبح تابعًا لها في providers.institution_id).
create or replace function public.institution_assign_nurse(
  p_institution uuid,
  p_provider    uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_kind public.provider_kind;
begin
  if not app_private.manages_institution(p_institution) then
    raise exception 'لا تملك صلاحية إسناد ممرضين لهذه المؤسسة' using errcode = '42501';
  end if;

  select kind into v_kind from public.providers where id = p_provider;
  if v_kind is null then
    raise exception 'مقدّم الخدمة غير موجود' using errcode = 'P0002';
  end if;
  if v_kind <> 'nurse' then
    raise exception 'الإسناد يخص الممرضين فقط' using errcode = '22023';
  end if;

  insert into public.institution_nurses (institution_id, provider_id, assigned_by)
  values (p_institution, p_provider, auth.uid())
  on conflict (institution_id, provider_id)
  do update set is_active = true;
end $$;

-- إسناد طلب خدمة إلى ممرض.
create or replace function public.institution_assign_request(
  p_request  uuid,
  p_provider uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_institution uuid;
begin
  select institution_id into v_institution
  from public.institution_service_requests where id = p_request;

  if v_institution is null then
    raise exception 'الطلب غير موجود' using errcode = 'P0002';
  end if;
  if not app_private.manages_institution(v_institution) then
    raise exception 'لا تملك صلاحية إسناد هذا الطلب' using errcode = '42501';
  end if;

  update public.institution_service_requests
  set assigned_provider_id = p_provider,
      status = 'assigned'
  where id = p_request;
end $$;

-- ============================================================================
-- الصلاحيات
-- ============================================================================
grant select, insert, update, delete on public.institution_branches to authenticated;
grant select, insert, update, delete on public.institution_departments to authenticated;
grant select, insert, update, delete on public.institution_staff to authenticated;
grant select, insert, update, delete on public.institution_shifts to authenticated;
grant select, insert, update, delete on public.institution_nurses to authenticated;
grant select, insert, update on public.institution_service_requests to authenticated;

grant execute on function public.register_institution(text, public.institution_type, text, text, text, text) to authenticated;
grant execute on function public.institution_add_staff(uuid, text, public.user_role, text) to authenticated;
grant execute on function public.institution_remove_staff(uuid, uuid) to authenticated;
grant execute on function public.institution_assign_nurse(uuid, uuid) to authenticated;
grant execute on function public.institution_assign_request(uuid, uuid) to authenticated;
