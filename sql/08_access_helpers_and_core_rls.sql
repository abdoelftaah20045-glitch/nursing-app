-- ============================================================================
-- 07 — دوال الصلاحيات + سياسات RLS للجداول الأساسية
-- كل فحص صلاحية يمر من دالة واحدة هنا، فلا تُكتب قواعد الوصول مرتين.
-- الدوال SECURITY DEFINER: تقرأ الجداول متجاوزة RLS، وهذا يمنع الدوران اللانهائي
-- بين سياسة جدول وسياسة جدول آخر.
-- يُشغَّل بعد 06.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create or replace function app_private.is_super_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.user_roles ur
    where ur.profile_id = auth.uid() and ur.role = 'super_admin'
  )
$$;

create or replace function app_private.has_role(p_role public.user_role)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.user_roles ur
    where ur.profile_id = auth.uid() and ur.role = p_role
  )
$$;

create or replace function app_private.my_institution_ids()
returns uuid[]
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(array_agg(distinct ur.institution_id), '{}'::uuid[])
  from public.user_roles ur
  where ur.profile_id = auth.uid() and ur.institution_id is not null
$$;

create or replace function app_private.is_member_of(p_institution uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.user_roles ur
    where ur.profile_id = auth.uid() and ur.institution_id = p_institution
  )
$$;

create or replace function app_private.is_staff_of(p_institution uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.user_roles ur
    where ur.profile_id = auth.uid()
      and ur.institution_id = p_institution
      and ur.role in ('agency_staff', 'hospital_staff')
  )
$$;

create or replace function app_private.manages_institution(p_institution uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select app_private.is_super_admin() or app_private.is_staff_of(p_institution)
$$;

-- هل الطالب الحالي موظف طاقم في نفس مؤسسة هذا المستخدم؟
create or replace function app_private.can_see_profile(p_profile uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    p_profile = auth.uid()
    or app_private.is_super_admin()
    or exists (
      select 1
      from public.user_roles viewer
      join public.user_roles target on target.institution_id = viewer.institution_id
      where viewer.profile_id = auth.uid()
        and viewer.role in ('agency_staff', 'hospital_staff')
        and target.profile_id = p_profile
    )
$$;

grant execute on function
  app_private.is_super_admin(),
  app_private.has_role(public.user_role),
  app_private.my_institution_ids(),
  app_private.is_member_of(uuid),
  app_private.is_staff_of(uuid),
  app_private.manages_institution(uuid),
  app_private.can_see_profile(uuid),
  app_private.current_profile_id()
to authenticated, service_role;

-- ---------------------------------------------------------------------------
-- institutions
-- ---------------------------------------------------------------------------
alter table public.institutions enable row level security;

drop policy if exists institutions_select on public.institutions;
create policy institutions_select on public.institutions
  for select to authenticated
  using (app_private.is_super_admin() or app_private.is_member_of(id));

drop policy if exists institutions_insert on public.institutions;
create policy institutions_insert on public.institutions
  for insert to authenticated
  with check (app_private.is_super_admin());

drop policy if exists institutions_update on public.institutions;
create policy institutions_update on public.institutions
  for update to authenticated
  using (app_private.manages_institution(id))
  with check (app_private.manages_institution(id));

drop policy if exists institutions_delete on public.institutions;
create policy institutions_delete on public.institutions
  for delete to authenticated
  using (app_private.is_super_admin());

-- موظف المؤسسة لا يغيّر نوعها ولا حالتها ولا مالكها؛ صلاحية الإيقاف للمشرف العام.
create or replace function app_private.guard_institution_update()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if app_private.is_super_admin() then
    return new;
  end if;
  if new.type <> old.type or new.status <> old.status
     or new.created_by is distinct from old.created_by then
    raise exception 'تغيير نوع المؤسسة أو حالتها يحتاج صلاحية المشرف العام' using errcode = '42501';
  end if;
  return new;
end;
$$;

drop trigger if exists institutions_guard_update on public.institutions;
create trigger institutions_guard_update
  before update on public.institutions
  for each row execute function app_private.guard_institution_update();

-- ---------------------------------------------------------------------------
-- profiles
-- ---------------------------------------------------------------------------
alter table public.profiles enable row level security;

drop policy if exists profiles_select on public.profiles;
create policy profiles_select on public.profiles
  for select to authenticated
  using (app_private.can_see_profile(id));

drop policy if exists profiles_insert_self on public.profiles;
create policy profiles_insert_self on public.profiles
  for insert to authenticated
  with check (id = auth.uid());

drop policy if exists profiles_update_self on public.profiles;
create policy profiles_update_self on public.profiles
  for update to authenticated
  using (id = auth.uid())
  with check (id = auth.uid());

create or replace function app_private.guard_profile_update()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.id <> old.id then
    raise exception 'لا يمكن تغيير معرّف الملف الشخصي' using errcode = '42501';
  end if;
  if new.is_active <> old.is_active and not app_private.is_super_admin() then
    raise exception 'تفعيل أو تعطيل الحساب يحتاج صلاحية المشرف العام' using errcode = '42501';
  end if;
  return new;
end;
$$;

drop trigger if exists profiles_guard_update on public.profiles;
create trigger profiles_guard_update
  before update on public.profiles
  for each row execute function app_private.guard_profile_update();

-- ---------------------------------------------------------------------------
-- user_roles
-- ---------------------------------------------------------------------------
alter table public.user_roles enable row level security;

drop policy if exists user_roles_select on public.user_roles;
create policy user_roles_select on public.user_roles
  for select to authenticated
  using (
    profile_id = auth.uid()
    or app_private.is_super_admin()
    or (institution_id is not null and app_private.is_staff_of(institution_id))
  );

drop policy if exists user_roles_insert on public.user_roles;
create policy user_roles_insert on public.user_roles
  for insert to authenticated
  with check (
    app_private.is_super_admin()
    or (
      profile_id = auth.uid()
      and institution_id is null
      and role in ('patient', 'nurse')
    )
    or (
      institution_id is not null
      and app_private.is_staff_of(institution_id)
      and role in ('agency_staff', 'hospital_staff', 'nurse')
    )
  );

drop policy if exists user_roles_delete on public.user_roles;
create policy user_roles_delete on public.user_roles
  for delete to authenticated
  using (
    app_private.is_super_admin()
    or (profile_id = auth.uid() and institution_id is null and role in ('patient', 'nurse'))
    or (institution_id is not null and app_private.is_staff_of(institution_id))
  );

-- ---------------------------------------------------------------------------
-- permissions / role_permissions (الجداول في الملف 07)
-- ---------------------------------------------------------------------------
drop policy if exists permissions_select on public.permissions;
create policy permissions_select on public.permissions
  for select to authenticated using (true);

drop policy if exists permissions_write on public.permissions;
create policy permissions_write on public.permissions
  for all to authenticated
  using (app_private.is_super_admin())
  with check (app_private.is_super_admin());

drop policy if exists role_permissions_select on public.role_permissions;
create policy role_permissions_select on public.role_permissions
  for select to authenticated using (true);

drop policy if exists role_permissions_write on public.role_permissions;
create policy role_permissions_write on public.role_permissions
  for all to authenticated
  using (app_private.is_super_admin())
  with check (app_private.is_super_admin());

-- هل يملك المستخدم الحالي صلاحية معيّنة؟ (للوصف وواجهة الإدارة؛ المنع الفعلي في RLS)
create or replace function app_private.has_permission(p_code text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select app_private.is_super_admin()
    or exists (
      select 1
      from public.user_roles ur
      join public.role_permissions rp on rp.role = ur.role
      where ur.profile_id = auth.uid() and rp.permission_code = p_code
    )
$$;

grant execute on function app_private.has_permission(text) to authenticated, service_role;
