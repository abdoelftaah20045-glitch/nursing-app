-- ============================================================================
-- 06 — أدوار المستخدمين
-- المستخدم قد يحمل أكثر من دور (مثال: ممرض وأيضًا مريض).
-- أدوار الطاقم (agency_staff / hospital_staff) مرتبطة بمؤسسة إلزاميًا.
-- الممرض قد يكون مستقلًا (بلا مؤسسة) أو تابعًا لوكالة (institution_id = الوكالة).
-- مُشغّل (trigger) يمنع منح دور في مؤسسة من نوع خاطئ.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.user_roles (
  id             uuid primary key default gen_random_uuid(),
  profile_id     uuid not null references public.profiles (id) on delete cascade,
  role           public.user_role not null,
  institution_id uuid references public.institutions (id) on delete cascade,
  granted_by     uuid references public.profiles (id) on delete set null,
  created_at     timestamptz not null default now(),
  constraint user_roles_scope_check check (
    (role in ('agency_staff', 'hospital_staff') and institution_id is not null)
    or (role in ('patient', 'super_admin') and institution_id is null)
    -- الممرض إمّا مستقل (بلا مؤسسة) أو تابع لوكالة تمريض
    or role = 'nurse'
  )
);

comment on table public.user_roles is
  'أدوار المستخدم. دور الطاقم يحمل institution_id وهو أساس عزل بيانات المؤسسة.';

create unique index if not exists user_roles_unique_key
  on public.user_roles (profile_id, role, coalesce(institution_id, '00000000-0000-0000-0000-000000000000'::uuid));

create index if not exists user_roles_institution_idx on public.user_roles (institution_id) where institution_id is not null;
create index if not exists user_roles_profile_idx on public.user_roles (profile_id);

-- منع منح دور طاقم في مؤسسة من نوع مختلف (مثل hospital_staff في وكالة).
create or replace function app_private.validate_user_role()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_type public.institution_type;
begin
  if new.institution_id is not null then
    select i.type into v_type from public.institutions i where i.id = new.institution_id;
    if v_type is null then
      raise exception 'المؤسسة % غير موجودة', new.institution_id using errcode = '23503';
    end if;
    if new.role = 'agency_staff' and v_type <> 'agency' then
      raise exception 'دور agency_staff يتطلب مؤسسة من نوع agency' using errcode = '23514';
    end if;
    if new.role = 'hospital_staff' and v_type <> 'hospital' then
      raise exception 'دور hospital_staff يتطلب مؤسسة من نوع hospital' using errcode = '23514';
    end if;
    if new.role = 'nurse' and v_type <> 'agency' then
      raise exception 'ارتباط الممرض بمؤسسة يكون عبر وكالة تمريض فقط' using errcode = '23514';
    end if;
    if new.role = 'patient' and new.institution_id is not null then
      raise exception 'دور المريض لا يرتبط بمؤسسة' using errcode = '23514';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists user_roles_validate on public.user_roles;
create trigger user_roles_validate
  before insert or update on public.user_roles
  for each row execute function app_private.validate_user_role();
