-- ============================================================================
-- run-all.sql — كل ميجريشنات قاعدة البيانات في ملف واحد.
--
-- هذا الملف مُولَّد من ملفات sql/ المرقّمة، بنفس ترتيبها، داخل معاملة واحدة.
-- لا تعدّله يدويًا؛ عدّل الملف المرقّم ثم أعد التوليد:
--     python3 scripts/build_run_all.py
--
-- التنفيذ على مشروع Supabase جديد: الصق الملف كاملًا في SQL Editor ثم Run.
-- كل الجداول والدوال والسياسات آمنة التكرار: تنفيذ الملف مرتين لا يُنشئ تكرارًا.
-- الملفات المرقّمة تبقى في sql/ للمراجعة وللتحقق من أي خطأ خطوة بخطوة.
-- ============================================================================

begin;

-- ===================== 01_extensions_and_schemas.sql =====================
-- ============================================================================
-- 01 — الامتدادات والمخططات الأساسية
-- ينشئ مخطط app_private للدوال المساعدة الداخلية (غير مكشوف للـ API).
-- ملاحظة: لا نحتاج أي امتداد إضافي. توليد المعرفات يستخدم gen_random_uuid()
-- وهي داخل PostgreSQL نفسه منذ الإصدار 13 (سوبابيز يشغّل 15 أو أحدث).
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create schema if not exists app_private;

revoke all on schema app_private from public;
grant usage on schema app_private to authenticated, service_role;

comment on schema app_private is
  'دوال مساعدة داخلية للصلاحيات (RLS). لا تُكشف عبر الـ API.';

-- ===================== 02_enums.sql =====================
-- ============================================================================
-- 02 — الأنواع (enums) المستخدمة في كل الجداول
-- القيم ثابتة ومقصودة: الأدوار، أنواع المؤسسات، حالات الاعتماد، أنواع الحجز...
-- لا يمكن حذف قيمة من enum لاحقًا، لذلك القيم هنا هي الحد الأدنى المطلوب فقط.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

do $$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'user_role' and n.nspname = 'public') then
    create type public.user_role as enum ('patient', 'nurse', 'agency_staff', 'hospital_staff', 'super_admin');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'institution_type' and n.nspname = 'public') then
    create type public.institution_type as enum ('agency', 'hospital');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'institution_status' and n.nspname = 'public') then
    create type public.institution_status as enum ('pending', 'active', 'suspended', 'closed');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'provider_kind' and n.nspname = 'public') then
    create type public.provider_kind as enum ('nurse', 'institution');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'provider_status' and n.nspname = 'public') then
    create type public.provider_status as enum ('draft', 'pending_review', 'approved', 'suspended');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'approval_status' and n.nspname = 'public') then
    create type public.approval_status as enum ('pending', 'approved', 'rejected', 'suspended');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'price_unit' and n.nspname = 'public') then
    create type public.price_unit as enum ('visit', 'hour', 'shift');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'booking_type' and n.nspname = 'public') then
    create type public.booking_type as enum ('immediate', 'scheduled', 'shift', 'recurring');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'booking_status' and n.nspname = 'public') then
    create type public.booking_status as enum (
      'requested', 'confirmed', 'in_progress', 'completed', 'cancelled', 'declined', 'no_show'
    );
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'document_type' and n.nspname = 'public') then
    create type public.document_type as enum ('national_id', 'nursing_license', 'medical_report', 'prescription', 'other');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'document_status' and n.nspname = 'public') then
    create type public.document_status as enum ('pending', 'verified', 'rejected');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'commission_scope' and n.nspname = 'public') then
    create type public.commission_scope as enum ('platform', 'institution');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'locale_code' and n.nspname = 'public') then
    create type public.locale_code as enum ('ar', 'en', 'fr', 'es', 'de');
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- إضافات المرحلة 3: التحقق، المؤهلات، الإشعارات، الشكاوى، التتبع، التقييمات
-- ---------------------------------------------------------------------------
do $$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'verification_status' and n.nspname = 'public') then
    create type public.verification_status as enum ('unverified', 'pending', 'verified', 'rejected');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'qualification_kind' and n.nspname = 'public') then
    create type public.qualification_kind as enum ('license', 'degree', 'certificate', 'training');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'notification_channel' and n.nspname = 'public') then
    create type public.notification_channel as enum ('in_app', 'push', 'email');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'notification_status' and n.nspname = 'public') then
    create type public.notification_status as enum ('pending', 'sent', 'failed', 'read');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'complaint_category' and n.nspname = 'public') then
    create type public.complaint_category as enum (
      'service_quality', 'safety', 'billing', 'conduct', 'technical', 'other'
    );
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'complaint_status' and n.nspname = 'public') then
    create type public.complaint_status as enum ('open', 'in_review', 'resolved', 'closed');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'tracking_source' and n.nspname = 'public') then
    create type public.tracking_source as enum ('provider_device', 'patient_device', 'system');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'review_status' and n.nspname = 'public') then
    create type public.review_status as enum ('published', 'pending_moderation', 'hidden');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'gender' and n.nspname = 'public') then
    create type public.gender as enum ('female', 'male', 'unspecified');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'service_location' and n.nspname = 'public') then
    create type public.service_location as enum ('home', 'center', 'hospital');
  end if;
end $$;

-- ===================== 03_utility_functions.sql =====================
-- ============================================================================
-- 03 — دوال مساعدة عامة
-- set_updated_at: تحديث عمود updated_at تلقائيًا عند أي تعديل.
-- current_profile_id: رقم المستخدم الحالي كما يصل من Supabase Auth.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create or replace function app_private.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create or replace function app_private.current_profile_id()
returns uuid
language sql
stable
as $$
  select auth.uid()
$$;

comment on function app_private.current_profile_id() is
  'معرّف المستخدم الحالي من توكن Supabase. NULL إذا لم يكن الطلب مسجّل الدخول.';

-- ===================== 04_institutions.sql =====================
-- ============================================================================
-- 04 — المؤسسات (المستأجرون / tenants)
-- كل وكالة تمريض أو مستشفى هو صف هنا، وكل بياناته تُربط بـ institution_id.
-- هذا الجدول هو جذر العزل بين المستأجرين.
-- الصلاحيات (RLS) تُضاف في الملف 07 لأنها تعتمد على دوال الصلاحيات.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.institutions (
  id            uuid primary key default gen_random_uuid(),
  name          text not null check (char_length(btrim(name)) between 2 and 200),
  type          public.institution_type not null,
  status        public.institution_status not null default 'pending',
  timezone      text not null default 'Africa/Cairo',
  contact_email text check (contact_email is null or contact_email ~* '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'),
  contact_phone text check (contact_phone is null or contact_phone ~ '^\+[1-9][0-9]{7,14}$'),
  address_line  text,
  city          text,
  country_code  char(2) not null default 'EG',
  created_by    uuid references auth.users (id) on delete set null,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

comment on table public.institutions is
  'المستأجر: وكالة تمريض أو مستشفى. institution_id في كل الجداول الأخرى يشير إلى هنا.';

create unique index if not exists institutions_name_type_key
  on public.institutions (lower(btrim(name)), type);

create index if not exists institutions_status_idx on public.institutions (status);

drop trigger if exists institutions_set_updated_at on public.institutions;
create trigger institutions_set_updated_at
  before update on public.institutions
  for each row execute function app_private.set_updated_at();

-- ===================== 05_profiles.sql =====================
-- ============================================================================
-- 05 — الملفات الشخصية
-- صف واحد لكل مستخدم في Supabase Auth (نفس المعرّف id).
-- رقم الهاتف هنا حقل بيانات شخصية فقط، وليس وسيلة تسجيل دخول.
-- إنشاء الصف تلقائيًا عند تسجيل مستخدم جديد في auth.users.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.profiles (
  id           uuid primary key references auth.users (id) on delete cascade,
  full_name    text not null default '' check (char_length(full_name) <= 120),
  phone        text check (phone is null or phone ~ '^\+[1-9][0-9]{7,14}$'),
  locale       public.locale_code not null default 'ar',
  is_active    boolean not null default true,
  last_seen_at timestamptz,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

comment on table public.profiles is
  'بيانات المستخدم الأساسية. الدور ليس هنا بل في user_roles، وقد يكون للمستخدم أكثر من دور.';

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function app_private.set_updated_at();

-- إنشاء الملف الشخصي والدور الأول تلقائيًا عند تسجيل مستخدم جديد.
-- التطبيق يرسل في بيانات التسجيل: full_name و phone و requested_role.
-- الدور المسموح هنا: patient أو nurse فقط. أي قيمة أخرى تصبح patient.
-- أدوار الطاقم والمشرف العام تُمنح من قاعدة البيانات، لا من التطبيق.
create or replace function app_private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_requested text := coalesce(new.raw_user_meta_data ->> 'requested_role', 'patient');
begin
  insert into public.profiles (id, full_name, phone)
  values (
    new.id,
    coalesce(nullif(btrim(new.raw_user_meta_data ->> 'full_name'), ''), ''),
    nullif(btrim(new.raw_user_meta_data ->> 'phone'), '')
  )
  on conflict (id) do nothing;

  if v_requested not in ('patient', 'nurse') then
    v_requested := 'patient';
  end if;

  insert into public.user_roles (profile_id, role)
  values (new.id, v_requested::public.user_role)
  on conflict do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function app_private.handle_new_user();

-- ===================== 06_user_roles.sql =====================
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

-- ===================== 07_permissions.sql =====================
-- ============================================================================
-- 07 — كتالوج الصلاحيات وربطها بالأدوار
-- RLS هي التي تفرض المنع فعليًا في قاعدة البيانات. هذا الجدول يصف الصلاحيات
-- بشكل صريح لتفيد لوحة الإدارة القادمة (من يوافق على ماذا) وواجهة التطبيق.
-- المشرف العام يملك كل الصلاحيات ضمنيًا. أدوار الطاقم تُمنح مجموعة محددة.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.permissions (
  code          text primary key check (code ~ '^[a-z_]{3,40}(\.[a-z_]{3,40})?$'),
  description_ar text not null,
  description_en text not null,
  created_at    timestamptz not null default now()
);

comment on table public.permissions is
  'كتالوج صلاحيات بأسماء ثابتة. الفرض الفعلي في سياسات RLS، وهذا للوصف والإدارة.';

create table if not exists public.role_permissions (
  role            public.user_role not null,
  permission_code text not null references public.permissions (code) on delete cascade,
  created_at      timestamptz not null default now(),
  primary key (role, permission_code)
);

insert into public.permissions (code, description_ar, description_en) values
  ('catalog.manage',        'إدارة كتالوج الخدمات والفئات',        'Manage the service catalog'),
  ('institutions.manage',   'إنشاء وإدارة المؤسسات',                'Create and manage institutions'),
  ('institutions.view',     'عرض بيانات المؤسسة',                   'View institution data'),
  ('users.view',            'عرض المستخدمين',                       'View users'),
  ('users.manage',          'إدارة المستخدمين وحالتهم',             'Manage users and their status'),
  ('providers.approve',     'اعتماد مقدّمي الخدمة وخدماتهم',        'Approve providers and their services'),
  ('credentials.verify',    'التحقق من مؤهلات الممرضين',            'Verify nurse credentials'),
  ('pricing.manage',        'إدارة الأسعار',                        'Manage pricing'),
  ('commissions.manage',    'إدارة قواعد العمولة',                  'Manage commission rules'),
  ('bookings.view_all',     'عرض كل الحجوزات',                      'View all bookings'),
  ('bookings.manage',       'إدارة الحجوزات',                       'Manage bookings'),
  ('documents.review',      'مراجعة المستندات',                     'Review documents'),
  ('complaints.manage',     'إدارة الشكاوى',                        'Manage complaints'),
  ('reviews.moderate',      'مراجعة التقييمات',                     'Moderate reviews'),
  ('reports.view',          'عرض التقارير',                         'View reports'),
  ('audit.view',            'عرض سجل التدقيق',                      'View the audit log'),
  ('notifications.send',    'إرسال إشعارات',                        'Send notifications')
on conflict (code) do nothing;

-- المشرف العام: كل الصلاحيات
insert into public.role_permissions (role, permission_code)
select 'super_admin', code from public.permissions
on conflict do nothing;

-- طاقم المؤسسة: ما يخص مؤسسته فقط (النطاق يُفرض في RLS، لا هنا)
insert into public.role_permissions (role, permission_code)
select r.role, p.code
from (values ('agency_staff'::public.user_role), ('hospital_staff'::public.user_role)) as r(role)
cross join (values
  ('institutions.view'), ('users.view'), ('providers.approve'), ('credentials.verify'),
  ('bookings.manage'), ('documents.review'), ('complaints.manage'), ('reports.view')
) as p(code)
on conflict do nothing;

alter table public.permissions enable row level security;
alter table public.role_permissions enable row level security;

-- السياسات في الملف 08 لأنها تعتمد على دوال الصلاحيات المعرّفة هناك.

-- ===================== 08_access_helpers_and_core_rls.sql =====================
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

-- ===================== 09_service_catalog.sql =====================
-- ============================================================================
-- 08 — كتالوج الخدمات
-- الفئات والخدمات التي تقدّمها المنصة (مثل: تغيير ضماد، تركيب محلول).
-- هذا كتالوج مركزي تديره المنصة فقط، وليس قائمة أسعار.
-- السعر يأتي من جدول provider_pricing لأن كل مقدّم خدمة يحدد سعره.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.service_categories (
  id         uuid primary key default gen_random_uuid(),
  code       text not null unique check (code ~ '^[a-z0-9_]{2,40}$'),
  name_ar    text not null check (char_length(btrim(name_ar)) > 0),
  name_en    text not null check (char_length(btrim(name_en)) > 0),
  name_fr    text,
  name_es    text,
  name_de    text,
  sort_order integer not null default 0,
  is_active  boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.service_categories is 'فئات الخدمات التمريضية. يديرها المشرف العام فقط.';

create table if not exists public.services (
  id                       uuid primary key default gen_random_uuid(),
  category_id              uuid not null references public.service_categories (id) on delete restrict,
  code                     text not null unique check (code ~ '^[a-z0-9_]{2,60}$'),
  name_ar                  text not null check (char_length(btrim(name_ar)) > 0),
  name_en                  text not null check (char_length(btrim(name_en)) > 0),
  name_fr                  text,
  name_es                  text,
  name_de                  text,
  description_ar           text,
  description_en           text,
  default_duration_minutes integer check (default_duration_minutes between 15 and 1440),
  requires_document        boolean not null default false,
  -- مؤهل مطلوب لمقدّم الخدمة (ترخيص/شهادة)؛ NULL يعني لا يشترط مؤهلًا محددًا
  required_credential_kind public.qualification_kind,
  -- المستلزمات التي يوفّرها المريض عادةً (قفازات، شاش، محلول...)
  supplies_required        text[] not null default '{}'::text[],
  -- أين تُقدَّم الخدمة: المنزل، المركز، المستشفى
  service_locations        public.service_location[] not null default array['home']::public.service_location[],
  sort_order               integer not null default 0,
  is_active                boolean not null default true,
  created_at               timestamptz not null default now(),
  updated_at               timestamptz not null default now()
);

comment on table public.services is
  'الخدمات التمريضية المعتمدة في المنصة. لا تحتوي أي سعر؛ السعر لكل مقدّم خدمة.';

create index if not exists services_category_idx on public.services (category_id);

drop trigger if exists service_categories_set_updated_at on public.service_categories;
create trigger service_categories_set_updated_at
  before update on public.service_categories
  for each row execute function app_private.set_updated_at();

drop trigger if exists services_set_updated_at on public.services;
create trigger services_set_updated_at
  before update on public.services
  for each row execute function app_private.set_updated_at();

alter table public.service_categories enable row level security;
alter table public.services enable row level security;

drop policy if exists service_categories_select on public.service_categories;
create policy service_categories_select on public.service_categories
  for select to authenticated
  using (is_active or app_private.is_super_admin());

drop policy if exists service_categories_write on public.service_categories;
create policy service_categories_write on public.service_categories
  for all to authenticated
  using (app_private.is_super_admin())
  with check (app_private.is_super_admin());

drop policy if exists services_select on public.services;
create policy services_select on public.services
  for select to authenticated
  using (is_active or app_private.is_super_admin());

drop policy if exists services_write on public.services;
create policy services_write on public.services
  for all to authenticated
  using (app_private.is_super_admin())
  with check (app_private.is_super_admin());

-- ===================== 10_providers.sql =====================
-- ============================================================================
-- 09 — مقدّمو الخدمة
-- مقدّم الخدمة إمّا ممرض (kind = nurse، مرتبط بملف شخصي، وقد يكون تابعًا لوكالة)
-- أو مؤسسة (kind = institution، مرتبطة بوكالة أو مستشفى).
-- الحالة (status) لا تُفتح للحجز إلا بعد الاعتماد.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.providers (
  id                     uuid primary key default gen_random_uuid(),
  kind                   public.provider_kind not null,
  profile_id             uuid references public.profiles (id) on delete cascade,
  institution_id         uuid references public.institutions (id) on delete cascade,
  display_name           text not null check (char_length(btrim(display_name)) between 2 and 160),
  headline               text check (headline is null or char_length(headline) <= 160),
  bio                    text check (bio is null or char_length(bio) <= 2000),
  status                 public.provider_status not null default 'draft',
  is_accepting_bookings  boolean not null default false,
  created_at             timestamptz not null default now(),
  updated_at             timestamptz not null default now(),
  constraint providers_owner_check check (
    (kind = 'nurse' and profile_id is not null)
    or (kind = 'institution' and institution_id is not null and profile_id is null)
  )
);

-- مشاركة التتبع المباشر أثناء الحجز: مطفأة افتراضيًا ويشغّلها مقدّم الخدمة بنفسه.
alter table public.providers
  add column if not exists share_tracking boolean not null default false;

comment on column public.providers.share_tracking is
  'هل يوافق مقدّم الخدمة على تسجيل نقاط موقعه أثناء الحجز؟ مطفأة افتراضيًا.';

comment on table public.providers is
  'مقدّم خدمة: ممرض مستقل أو مؤسسة. هذا هو الطرف الذي يُحجز معه.';

create unique index if not exists providers_profile_key on public.providers (profile_id) where profile_id is not null;
-- مؤسسة واحدة لكل مؤسسة، بينما عدة ممرضين قد يتبعون نفس الوكالة.
create unique index if not exists providers_institution_key
  on public.providers (institution_id) where kind = 'institution';
create index if not exists providers_status_idx on public.providers (status);

drop trigger if exists providers_set_updated_at on public.providers;
create trigger providers_set_updated_at
  before update on public.providers
  for each row execute function app_private.set_updated_at();

-- ---------------------------------------------------------------------------
-- دوال الصلاحية الخاصة بمقدّمي الخدمة
-- ---------------------------------------------------------------------------
create or replace function app_private.owns_provider(p_provider uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.providers p
    where p.id = p_provider and p.profile_id = auth.uid()
  )
$$;

create or replace function app_private.can_manage_provider(p_provider uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    app_private.is_super_admin()
    or exists (
      select 1 from public.providers p
      where p.id = p_provider
        and (
          p.profile_id = auth.uid()
          or (p.institution_id is not null and app_private.is_staff_of(p.institution_id))
        )
    )
$$;

-- هل يظهر مقدّم الخدمة في التطبيق؟ (معتمد، أو يديره المستخدم الحالي)
create or replace function app_private.provider_is_visible(p_provider uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.providers p
    where p.id = p_provider
      and (p.status = 'approved' or app_private.can_manage_provider(p.id))
  )
$$;

grant execute on function
  app_private.owns_provider(uuid),
  app_private.can_manage_provider(uuid),
  app_private.provider_is_visible(uuid)
to authenticated, service_role;

-- ---------------------------------------------------------------------------
-- RLS
-- ---------------------------------------------------------------------------
alter table public.providers enable row level security;

drop policy if exists providers_select on public.providers;
create policy providers_select on public.providers
  for select to authenticated
  using (status = 'approved' or app_private.can_manage_provider(id));

drop policy if exists providers_insert on public.providers;
create policy providers_insert on public.providers
  for insert to authenticated
  with check (
    app_private.is_super_admin()
    or (kind = 'nurse' and profile_id = auth.uid())
    or (kind = 'institution' and institution_id is not null and app_private.is_staff_of(institution_id))
  );

drop policy if exists providers_update on public.providers;
create policy providers_update on public.providers
  for update to authenticated
  using (app_private.can_manage_provider(id))
  with check (app_private.can_manage_provider(id));

drop policy if exists providers_delete on public.providers;
create policy providers_delete on public.providers
  for delete to authenticated
  using (app_private.is_super_admin());

-- الممرض التابع لوكالة: يجب أن يكون عضوًا في تلك الوكالة، وأن تكون وكالة.
create or replace function app_private.validate_nurse_provider()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_type public.institution_type;
begin
  if new.kind = 'nurse' and new.institution_id is not null then
    select i.type into v_type from public.institutions i where i.id = new.institution_id;
    if v_type is distinct from 'agency' then
      raise exception 'الممرض يتبع وكالة تمريض فقط' using errcode = '23514';
    end if;
    if not app_private.is_member_of(new.institution_id) and not app_private.is_super_admin() then
      raise exception 'لا يمكن الانضمام إلى وكالة لست عضوًا فيها' using errcode = '42501';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists providers_validate on public.providers;
create trigger providers_validate
  before insert on public.providers
  for each row execute function app_private.validate_nurse_provider();

-- المالك لا يغيّر هوية مقدّم الخدمة ولا حالته؛ الاعتماد للمشرف العام فقط.
create or replace function app_private.guard_provider_update()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.kind <> old.kind
     or new.profile_id is distinct from old.profile_id
     or new.institution_id is distinct from old.institution_id then
    raise exception 'لا يمكن تغيير هوية مقدّم الخدمة' using errcode = '42501';
  end if;

  if new.status <> old.status and not app_private.is_super_admin() then
    raise exception 'اعتماد أو إيقاف مقدّم الخدمة يحتاج صلاحية المشرف العام' using errcode = '42501';
  end if;

  return new;
end;
$$;

drop trigger if exists providers_guard_update on public.providers;
create trigger providers_guard_update
  before update on public.providers
  for each row execute function app_private.guard_provider_update();

-- ===================== 11_provider_services.sql =====================
-- ============================================================================
-- 10 — خدمات مقدّم الخدمة واعتمادها
-- كل صف = "هذا الممرض/المؤسسة تقدّم هذه الخدمة"، بحالة اعتماد.
-- لا يظهر مقدّم الخدمة في البحث عن خدمة قبل أن تُعتمد.
-- من يعتمد: المشرف العام، أو موظف المؤسسة بالنسبة لمقدّمي خدمتها.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.provider_services (
  id              uuid primary key default gen_random_uuid(),
  provider_id     uuid not null references public.providers (id) on delete cascade,
  service_id      uuid not null references public.services (id) on delete restrict,
  approval_status public.approval_status not null default 'pending',
  is_active       boolean not null default true,
  submitted_at    timestamptz not null default now(),
  reviewed_at     timestamptz,
  reviewed_by     uuid references public.profiles (id) on delete set null,
  review_note     text check (review_note is null or char_length(review_note) <= 500),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  unique (provider_id, service_id)
);

comment on table public.provider_services is
  'ربط مقدّم الخدمة بالخدمة، مع حالة اعتماد. الاعتماد شرط الظهور للحجز.';

create index if not exists provider_services_service_idx on public.provider_services (service_id);
create index if not exists provider_services_status_idx on public.provider_services (approval_status);

drop trigger if exists provider_services_set_updated_at on public.provider_services;
create trigger provider_services_set_updated_at
  before update on public.provider_services
  for each row execute function app_private.set_updated_at();

create or replace function app_private.can_review_provider_service(p_provider uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    app_private.is_super_admin()
    or exists (
      select 1 from public.providers p
      where p.id = p_provider
        and p.institution_id is not null
        and app_private.is_staff_of(p.institution_id)
    )
$$;

create or replace function app_private.provider_service_is_bookable(p_provider_service uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.provider_services ps
    join public.providers p on p.id = ps.provider_id
    join public.services s on s.id = ps.service_id
    where ps.id = p_provider_service
      and ps.approval_status = 'approved'
      and ps.is_active
      and p.status = 'approved'
      and p.is_accepting_bookings
      and s.is_active
  )
$$;

grant execute on function
  app_private.can_review_provider_service(uuid),
  app_private.provider_service_is_bookable(uuid)
to authenticated, service_role;

alter table public.provider_services enable row level security;

drop policy if exists provider_services_select on public.provider_services;
create policy provider_services_select on public.provider_services
  for select to authenticated
  using (
    app_private.can_manage_provider(provider_id)
    or (
      approval_status = 'approved'
      and is_active
      and app_private.provider_is_visible(provider_id)
    )
  );

drop policy if exists provider_services_insert on public.provider_services;
create policy provider_services_insert on public.provider_services
  for insert to authenticated
  with check (app_private.can_manage_provider(provider_id));

drop policy if exists provider_services_update on public.provider_services;
create policy provider_services_update on public.provider_services
  for update to authenticated
  using (app_private.can_manage_provider(provider_id) or app_private.can_review_provider_service(provider_id))
  with check (app_private.can_manage_provider(provider_id) or app_private.can_review_provider_service(provider_id));

drop policy if exists provider_services_delete on public.provider_services;
create policy provider_services_delete on public.provider_services
  for delete to authenticated
  using (app_private.can_manage_provider(provider_id) and approval_status = 'pending');

-- المالك يطلب الاعتماد فقط، ولا يعتمد نفسه.
create or replace function app_private.guard_provider_service()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_reviewer boolean := app_private.can_review_provider_service(new.provider_id);
begin
  if tg_op = 'INSERT' then
    if not v_reviewer then
      new.approval_status := 'pending';
      new.reviewed_at := null;
      new.reviewed_by := null;
      new.review_note := null;
    end if;
    new.submitted_at := now();
    return new;
  end if;

  if (new.approval_status <> old.approval_status
      or new.reviewed_by is distinct from old.reviewed_by
      or new.review_note is distinct from old.review_note)
     and not v_reviewer then
    raise exception 'اعتماد الخدمة يحتاج صلاحية المراجع' using errcode = '42501';
  end if;

  if new.provider_id <> old.provider_id or new.service_id <> old.service_id then
    raise exception 'لا يمكن تغيير مقدّم الخدمة أو الخدمة بعد الإنشاء' using errcode = '42501';
  end if;

  if new.approval_status <> old.approval_status then
    new.reviewed_at := now();
    new.reviewed_by := auth.uid();
  end if;

  return new;
end;
$$;

drop trigger if exists provider_services_guard on public.provider_services;
create trigger provider_services_guard
  before insert or update on public.provider_services
  for each row execute function app_private.guard_provider_service();

-- ===================== 12_provider_pricing.sql =====================
-- ============================================================================
-- 11 — أسعار مقدّمي الخدمة
-- سعر لكل (مقدّم خدمة + خدمة)، بوحدة: زيارة أو ساعة أو شيفت.
-- السعر يُخزَّن كعدد صحيح بالقرش (أصغر وحدة في العملة) لتجنّب أخطاء الكسور.
-- عند تغيير السعر يُغلق السعر القديم بتاريخ، فلا يتغيّر سعر حجز قديم بأثر رجعي.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create or replace function app_private.provider_service_visible(p_provider_service uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.provider_services ps
    where ps.id = p_provider_service
      and (
        app_private.can_manage_provider(ps.provider_id)
        or (
          ps.approval_status = 'approved'
          and ps.is_active
          and app_private.provider_is_visible(ps.provider_id)
        )
      )
  )
$$;

grant execute on function app_private.provider_service_visible(uuid) to authenticated, service_role;

create table if not exists public.provider_pricing (
  id                  uuid primary key default gen_random_uuid(),
  provider_service_id uuid not null references public.provider_services (id) on delete cascade,
  amount_minor        bigint not null check (amount_minor > 0),
  currency            char(3) not null default 'EGP' check (currency ~ '^[A-Z]{3}$'),
  unit                public.price_unit not null,
  effective_from      timestamptz not null default now(),
  effective_to        timestamptz,
  created_by          uuid references public.profiles (id) on delete set null,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  constraint provider_pricing_period_check check (effective_to is null or effective_to > effective_from)
);

comment on table public.provider_pricing is
  'السعر الحالي والتاريخي لكل خدمة يقدّمها مقدّم الخدمة. amount_minor = القرش.';

-- سعر حالي واحد فقط لكل خدمة مقدّم الخدمة.
create unique index if not exists provider_pricing_active_key
  on public.provider_pricing (provider_service_id) where effective_to is null;

drop trigger if exists provider_pricing_set_updated_at on public.provider_pricing;
create trigger provider_pricing_set_updated_at
  before update on public.provider_pricing
  for each row execute function app_private.set_updated_at();

create or replace function app_private.prepare_provider_pricing()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_provider uuid;
begin
  select ps.provider_id into v_provider
  from public.provider_services ps where ps.id = new.provider_service_id;

  if v_provider is null then
    raise exception 'خدمة مقدّم الخدمة % غير موجودة', new.provider_service_id using errcode = '23503';
  end if;

  if not app_private.can_manage_provider(v_provider) then
    raise exception 'تعديل السعر يحتاج صلاحية إدارة مقدّم الخدمة' using errcode = '42501';
  end if;

  if tg_op = 'INSERT' then
    new.created_by := coalesce(new.created_by, auth.uid());
  end if;

  return new;
end;
$$;

drop trigger if exists provider_pricing_guard on public.provider_pricing;
create trigger provider_pricing_guard
  before insert or update on public.provider_pricing
  for each row execute function app_private.prepare_provider_pricing();

alter table public.provider_pricing enable row level security;

drop policy if exists provider_pricing_select on public.provider_pricing;
create policy provider_pricing_select on public.provider_pricing
  for select to authenticated
  using (app_private.provider_service_visible(provider_service_id));

drop policy if exists provider_pricing_write on public.provider_pricing;
create policy provider_pricing_write on public.provider_pricing
  for all to authenticated
  using (
    app_private.can_manage_provider(
      (select ps.provider_id from public.provider_services ps where ps.id = provider_service_id)
    )
  )
  with check (
    app_private.can_manage_provider(
      (select ps.provider_id from public.provider_services ps where ps.id = provider_service_id)
    )
  );

-- ===================== 13_commission_rules.sql =====================
-- ============================================================================
-- 12 — قواعد العمولة
-- عمولة المنصة (scope = platform) وعمولة المؤسسة (scope = institution).
-- النسبة تُخزَّن basis points: 1500 = 15%. يمكن أن تكون لكل فئة خدمات.
-- القاعدة السارية = الأحدث بتاريخ بداية ولم يُغلق بعد.
-- حجز جديد ينسخ قيم العمولة وقت الحجز، فلا تتغيّر عمولة حجز قديم.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.commission_rules (
  id                  uuid primary key default gen_random_uuid(),
  scope               public.commission_scope not null,
  institution_id      uuid references public.institutions (id) on delete cascade,
  service_category_id uuid references public.service_categories (id) on delete cascade,
  rate_bps            integer not null check (rate_bps between 0 and 10000),
  fixed_fee_minor     bigint not null default 0 check (fixed_fee_minor >= 0),
  currency            char(3) not null default 'EGP' check (currency ~ '^[A-Z]{3}$'),
  effective_from      timestamptz not null default now(),
  effective_to        timestamptz,
  created_by          uuid references public.profiles (id) on delete set null,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  constraint commission_scope_check check (
    (scope = 'platform' and institution_id is null)
    or (scope = 'institution' and institution_id is not null)
  ),
  constraint commission_period_check check (effective_to is null or effective_to > effective_from)
);

comment on table public.commission_rules is
  'نسبة عمولة المنصة أو المؤسسة، لكل فئة خدمات أو لكل الخدمات. rate_bps = 10000 يعني 100%.';

create unique index if not exists commission_rules_active_key
  on public.commission_rules (
    scope,
    coalesce(institution_id, '00000000-0000-0000-0000-000000000000'::uuid),
    coalesce(service_category_id, '00000000-0000-0000-0000-000000000000'::uuid)
  )
  where effective_to is null;

drop trigger if exists commission_rules_set_updated_at on public.commission_rules;
create trigger commission_rules_set_updated_at
  before update on public.commission_rules
  for each row execute function app_private.set_updated_at();

alter table public.commission_rules enable row level security;

drop policy if exists commission_rules_select on public.commission_rules;
create policy commission_rules_select on public.commission_rules
  for select to authenticated
  using (
    scope = 'platform'
    or app_private.is_super_admin()
    or (institution_id is not null and app_private.is_member_of(institution_id))
  );

drop policy if exists commission_rules_insert on public.commission_rules;
create policy commission_rules_insert on public.commission_rules
  for insert to authenticated
  with check (
    app_private.is_super_admin()
    or (scope = 'institution' and institution_id is not null and app_private.is_staff_of(institution_id))
  );

drop policy if exists commission_rules_update on public.commission_rules;
create policy commission_rules_update on public.commission_rules
  for update to authenticated
  using (
    app_private.is_super_admin()
    or (scope = 'institution' and institution_id is not null and app_private.is_staff_of(institution_id))
  )
  with check (
    app_private.is_super_admin()
    or (scope = 'institution' and institution_id is not null and app_private.is_staff_of(institution_id))
  );

drop policy if exists commission_rules_delete on public.commission_rules;
create policy commission_rules_delete on public.commission_rules
  for delete to authenticated
  using (app_private.is_super_admin());

create or replace function app_private.prepare_commission_rule()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.created_by := coalesce(new.created_by, auth.uid());
  end if;
  if tg_op = 'UPDATE' and (new.scope <> old.scope
      or new.institution_id is distinct from old.institution_id
      or new.service_category_id is distinct from old.service_category_id) then
    raise exception 'لا يمكن تغيير نطاق قاعدة العمولة بعد إنشائها؛ أنشئ قاعدة جديدة وأغلق القديمة' using errcode = '42501';
  end if;
  return new;
end;
$$;

drop trigger if exists commission_rules_guard on public.commission_rules;
create trigger commission_rules_guard
  before insert or update on public.commission_rules
  for each row execute function app_private.prepare_commission_rule();

-- ===================== 14_availability.sql =====================
-- ============================================================================
-- 13 — أوقات العمل والاستثناءات
-- availability_rules: جدول أسبوعي متكرر (مثال: كل أحد 9ص–5م).
-- availability_exceptions: استثناء بتاريخ محدد (إجازة أو ساعات إضافية).
-- weekday: 0 = الأحد ... 6 = السبت (نفس ترتيب DateTime.weekday في التطبيق: 1 = الاثنين،
-- لذلك التطبيق يحوّل قبل الإرسال).
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.availability_rules (
  id          uuid primary key default gen_random_uuid(),
  provider_id uuid not null references public.providers (id) on delete cascade,
  weekday     smallint not null check (weekday between 0 and 6),
  start_time  time not null,
  end_time    time not null,
  timezone    text not null default 'Africa/Cairo',
  is_active   boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  constraint availability_rules_window_check check (end_time > start_time)
);

create unique index if not exists availability_rules_key
  on public.availability_rules (provider_id, weekday, start_time, end_time);

create table if not exists public.availability_exceptions (
  id             uuid primary key default gen_random_uuid(),
  provider_id    uuid not null references public.providers (id) on delete cascade,
  exception_date date not null,
  start_time     time,
  end_time       time,
  is_available   boolean not null default false,
  reason         text check (reason is null or char_length(reason) <= 200),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  constraint availability_exceptions_window_check check (
    (start_time is null and end_time is null)
    or (start_time is not null and end_time is not null and end_time > start_time)
  )
);

create unique index if not exists availability_exceptions_key
  on public.availability_exceptions (provider_id, exception_date, coalesce(start_time, '00:00'::time));

create index if not exists availability_rules_provider_idx on public.availability_rules (provider_id);
create index if not exists availability_exceptions_provider_idx on public.availability_exceptions (provider_id, exception_date);

drop trigger if exists availability_rules_set_updated_at on public.availability_rules;
create trigger availability_rules_set_updated_at
  before update on public.availability_rules
  for each row execute function app_private.set_updated_at();

drop trigger if exists availability_exceptions_set_updated_at on public.availability_exceptions;
create trigger availability_exceptions_set_updated_at
  before update on public.availability_exceptions
  for each row execute function app_private.set_updated_at();

alter table public.availability_rules enable row level security;
alter table public.availability_exceptions enable row level security;

drop policy if exists availability_rules_select on public.availability_rules;
create policy availability_rules_select on public.availability_rules
  for select to authenticated
  using (app_private.can_manage_provider(provider_id) or app_private.provider_is_visible(provider_id));

drop policy if exists availability_rules_write on public.availability_rules;
create policy availability_rules_write on public.availability_rules
  for all to authenticated
  using (app_private.can_manage_provider(provider_id))
  with check (app_private.can_manage_provider(provider_id));

drop policy if exists availability_exceptions_select on public.availability_exceptions;
create policy availability_exceptions_select on public.availability_exceptions
  for select to authenticated
  using (app_private.can_manage_provider(provider_id) or app_private.provider_is_visible(provider_id));

drop policy if exists availability_exceptions_write on public.availability_exceptions;
create policy availability_exceptions_write on public.availability_exceptions
  for all to authenticated
  using (app_private.can_manage_provider(provider_id))
  with check (app_private.can_manage_provider(provider_id));

-- ===================== 15_bookings.sql =====================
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

-- ===================== 16_booking_financials.sql =====================
-- ============================================================================
-- 20 — التفصيل المالي الثابت لكل حجز
-- يُكتب مرة واحدة عند إنشاء الحجز، ويُمنع تعديله أو حذفه من أي أحد.
-- يحتوي: سعر الخدمة، نسبة العمولة وقيمتها، رسوم المنصة، أي رسوم إضافية،
-- صافي مستحق مقدّم الخدمة، والإجمالي المستحق على المريض.
-- لا يُعاد حساب حجز قديم أبدًا عند تغيير الأسعار أو قواعد العمولة.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.booking_financials (
  booking_id             uuid primary key references public.bookings (id) on delete cascade,
  service_price_minor    bigint not null check (service_price_minor >= 0),
  commission_rate_bps    integer not null check (commission_rate_bps between 0 and 10000),
  commission_amount_minor bigint not null check (commission_amount_minor >= 0),
  platform_fee_minor     bigint not null default 0 check (platform_fee_minor >= 0),
  additional_fees_minor  bigint not null default 0 check (additional_fees_minor >= 0),
  provider_net_minor     bigint not null check (provider_net_minor >= 0),
  total_minor            bigint not null check (total_minor >= 0),
  currency               char(3) not null check (currency ~ '^[A-Z]{3}$'),
  snapshot               jsonb not null default '{}'::jsonb,
  created_at             timestamptz not null default now()
);

comment on table public.booking_financials is
  'لقطة مالية ثابتة للحجز: تُنشأ مرة واحدة ولا تُعدَّل ولا تُحذف.';

create or replace function app_private.create_booking_financials()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_commission bigint;
  v_platform_fee bigint := 0;
  v_additional bigint := 0;
  v_net bigint;
begin
  v_commission := (new.price_minor * new.commission_rate_bps) / 10000
                  + new.commission_fixed_minor;
  if v_commission > new.price_minor then
    v_commission := new.price_minor;
  end if;
  v_net := new.price_minor - v_commission - v_platform_fee;

  insert into public.booking_financials (
    booking_id, service_price_minor, commission_rate_bps, commission_amount_minor,
    platform_fee_minor, additional_fees_minor, provider_net_minor, total_minor,
    currency, snapshot
  ) values (
    new.id, new.price_minor, new.commission_rate_bps, v_commission,
    v_platform_fee, v_additional, v_net,
    new.price_minor + v_additional + v_platform_fee,
    new.currency,
    jsonb_build_object(
      'booking_type', new.booking_type,
      'unit', 'visit',
      'captured_at', now()
    )
  );

  return null;
end;
$$;

drop trigger if exists bookings_create_financials on public.bookings;
create trigger bookings_create_financials
  after insert on public.bookings
  for each row execute function app_private.create_booking_financials();

-- منع أي تعديل أو حذف: اللقطة المالية لا تتغير.
create or replace function app_private.block_financial_changes()
returns trigger
language plpgsql
as $$
begin
  raise exception 'اللقطة المالية للحجز غير قابلة للتعديل أو الحذف' using errcode = '42501';
end;
$$;

drop trigger if exists booking_financials_immutable on public.booking_financials;
create trigger booking_financials_immutable
  before update or delete on public.booking_financials
  for each row execute function app_private.block_financial_changes();

alter table public.booking_financials enable row level security;

drop policy if exists booking_financials_select on public.booking_financials;
create policy booking_financials_select on public.booking_financials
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

-- ===================== 17_booking_status_history.sql =====================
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

-- ===================== 18_booking_tracking.sql =====================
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

-- ===================== 19_patient_profiles.sql =====================
-- ============================================================================
-- 11 — تفاصيل المريض
-- صف واحد لكل مستخدم بدور مريض: بيانات شخصية وطبية يحتاجها الممرض قبل الزيارة.
-- هذه بيانات صحية: لا تُقرأ إلا من صاحبها، أو المشرف العام، أو طرف معالج في
-- حجز قائم (وليس حجزًا منتهيًا أو ملغيًا). لا تُعرض في أي قائمة عامة.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.patient_profiles (
  profile_id             uuid primary key references public.profiles (id) on delete cascade,
  date_of_birth          date check (date_of_birth is null or date_of_birth > '1900-01-01'),
  gender                 public.gender not null default 'unspecified',
  blood_type             text check (blood_type is null or blood_type in
                           ('A+','A-','B+','B-','AB+','AB-','O+','O-','unknown')),
  chronic_conditions     text check (chronic_conditions is null or char_length(chronic_conditions) <= 2000),
  allergies              text check (allergies is null or char_length(allergies) <= 2000),
  current_medications    text check (current_medications is null or char_length(current_medications) <= 2000),
  mobility_notes         text check (mobility_notes is null or char_length(mobility_notes) <= 1000),
  emergency_contact_name text check (emergency_contact_name is null or char_length(emergency_contact_name) <= 120),
  emergency_contact_phone text check (emergency_contact_phone is null or emergency_contact_phone ~ '^\+[1-9][0-9]{7,14}$'),
  preferred_language     public.locale_code not null default 'ar',
  notes_for_provider     text check (notes_for_provider is null or char_length(notes_for_provider) <= 2000),
  created_at             timestamptz not null default now(),
  updated_at             timestamptz not null default now()
);

comment on table public.patient_profiles is
  'بيانات صحية للمريض. الوصول محصور بصاحبه والطرف المعالج في حجز قائم.';

drop trigger if exists patient_profiles_set_updated_at on public.patient_profiles;
create trigger patient_profiles_set_updated_at
  before update on public.patient_profiles
  for each row execute function app_private.set_updated_at();

-- الطرف المعالج = الممرض صاحب مقدّم الخدمة، أو موظف المؤسسة المعيَّن على هذا
-- الحجز تحديدًا. مجرد العمل في نفس المؤسسة لا يكفي.
create or replace function app_private.is_treating_patient(p_patient uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.bookings b
    where b.patient_id = p_patient
      and b.status in ('confirmed', 'in_progress')
      and (
        app_private.owns_provider(b.provider_id)
        or coalesce(b.assigned_staff_profile_id = auth.uid(), false)
      )
  )
$$;

-- قراءة الصف الكامل محصورة بصاحبه والمشرف العام. الطاقم المعالج لا يقرأ الجدول
-- مباشرة؛ يقرأ الحقول الطبية الدنيا عبر booking_patient_medical() وبموافقة صريحة.
create or replace function app_private.can_read_patient_medical(p_patient uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select p_patient = auth.uid() or app_private.is_super_admin()
$$;

grant execute on function
  app_private.is_treating_patient(uuid),
  app_private.can_read_patient_medical(uuid)
to authenticated, service_role;

alter table public.patient_profiles enable row level security;

drop policy if exists patient_profiles_select on public.patient_profiles;
create policy patient_profiles_select on public.patient_profiles
  for select to authenticated
  using (app_private.can_read_patient_medical(profile_id));

drop policy if exists patient_profiles_insert on public.patient_profiles;
create policy patient_profiles_insert on public.patient_profiles
  for insert to authenticated
  with check (profile_id = auth.uid());

drop policy if exists patient_profiles_update on public.patient_profiles;
create policy patient_profiles_update on public.patient_profiles
  for update to authenticated
  using (profile_id = auth.uid())
  with check (profile_id = auth.uid());

-- ---------------------------------------------------------------------------
-- الحد الأدنى الذي يحتاجه المعالج فعليًا قبل الزيارة.
-- بلا تاريخ ميلاد، بلا نوع، بلا جهات اتصال طوارئ، بلا لغة مفضّلة.
-- الشروط: موافقة المريض الصريحة + حجز نشط + أن يكون الطالب معيَّنًا على هذا الحجز.
-- ---------------------------------------------------------------------------
create or replace function public.booking_patient_medical(p_booking uuid)
returns table (
  blood_type          text,
  allergies           text,
  chronic_conditions  text,
  current_medications text,
  mobility_notes      text,
  notes_for_provider  text
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_patient uuid;
  v_status  public.booking_status;
  v_allowed boolean;
  v_consent boolean;
begin
  select b.patient_id, b.status,
         (app_private.owns_provider(b.provider_id)
          or coalesce(b.assigned_staff_profile_id = auth.uid(), false))
    into v_patient, v_status, v_allowed
  from public.bookings b
  where b.id = p_booking;

  if v_patient is null then
    return;
  end if;

  if not coalesce(v_allowed, false) and not app_private.is_super_admin() then
    return;
  end if;

  if v_status not in ('confirmed', 'in_progress') then
    return;
  end if;

  select pp.medical_share_consent into v_consent
  from public.patient_profiles pp
  where pp.profile_id = v_patient;

  if not coalesce(v_consent, false) then
    return;
  end if;

  return query
  select pp.blood_type, pp.allergies, pp.chronic_conditions,
         pp.current_medications, pp.mobility_notes, pp.notes_for_provider
  from public.patient_profiles pp
  where pp.profile_id = v_patient;
end $$;

comment on function public.booking_patient_medical is
  'الحقول الطبية الدنيا للمعالج المعيَّن على حجز نشط وبموافقة المريض الصريحة.';

grant execute on function public.booking_patient_medical(uuid) to authenticated, service_role;

-- ===================== 20_patient_addresses.sql =====================
-- ============================================================================
-- 12 — عناوين المريض
-- المريض قد يطلب الخدمة في أكثر من مكان (بيت، بيت العائلة، عمل).
-- الإحداثيات محفوظة هنا لتُستخدم في البحث القريب والتتبع لاحقًا.
-- العنوان نفسه لا يُنسخ إلى أي جدول عام: الحجز يحفظ نسخة وقت الإنشاء.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.patient_addresses (
  id            uuid primary key default gen_random_uuid(),
  patient_id    uuid not null references public.patient_profiles (profile_id) on delete cascade,
  label         text not null check (char_length(btrim(label)) between 1 and 60),
  address_line  text not null check (char_length(btrim(address_line)) between 3 and 300),
  city          text not null check (char_length(btrim(city)) between 2 and 120),
  district      text check (district is null or char_length(district) <= 120),
  latitude      double precision check (latitude is null or latitude between -90 and 90),
  longitude     double precision check (longitude is null or longitude between -180 and 180),
  access_notes  text check (access_notes is null or char_length(access_notes) <= 500),
  is_default    boolean not null default false,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

create index if not exists patient_addresses_patient_idx on public.patient_addresses (patient_id);
create unique index if not exists patient_addresses_one_default
  on public.patient_addresses (patient_id) where is_default;

drop trigger if exists patient_addresses_set_updated_at on public.patient_addresses;
create trigger patient_addresses_set_updated_at
  before update on public.patient_addresses
  for each row execute function app_private.set_updated_at();

alter table public.patient_addresses enable row level security;

drop policy if exists patient_addresses_select on public.patient_addresses;
create policy patient_addresses_select on public.patient_addresses
  for select to authenticated
  using (patient_id = auth.uid() or app_private.is_super_admin());

drop policy if exists patient_addresses_write on public.patient_addresses;
create policy patient_addresses_write on public.patient_addresses
  for all to authenticated
  using (patient_id = auth.uid())
  with check (patient_id = auth.uid());

-- ===================== 21_nurse_profiles.sql =====================
-- ============================================================================
-- 13 — تفاصيل الممرض
-- صف واحد لكل مقدّم خدمة من نوع nurse. يحتوي ما يراه المريض في البروفايل:
-- الخبرة، اللغات، نطاق التغطية، نوع الزيارة، وصورة شخصية في مخزن خاص.
-- بيانات الترخيص الحساسة ليست هنا، بل في nurse_credentials (الملف 14).
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.nurse_profiles (
  provider_id        uuid primary key references public.providers (id) on delete cascade,
  years_experience   integer not null default 0 check (years_experience between 0 and 60),
  about              text check (about is null or char_length(about) <= 2000),
  languages          text[] not null default array['ar']::text[],
  home_visits        boolean not null default true,
  center_visits      boolean not null default false,
  service_radius_km  integer check (service_radius_km is null or service_radius_km between 1 and 200),
  max_daily_bookings integer check (max_daily_bookings is null or max_daily_bookings between 1 and 20),
  avatar_path        text check (avatar_path is null or avatar_path ~ '^[0-9a-f-]{36}/[A-Za-z0-9._-]{1,120}$'),
  verification_status public.verification_status not null default 'unverified',
  verified_at        timestamptz,
  verified_by        uuid references public.profiles (id) on delete set null,
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now()
);

comment on table public.nurse_profiles is
  'الملف المهني العلني للممرض. صورة الشخصية مسار داخل bucket خاص (avatars).';

create index if not exists nurse_profiles_verification_idx on public.nurse_profiles (verification_status);

drop trigger if exists nurse_profiles_set_updated_at on public.nurse_profiles;
create trigger nurse_profiles_set_updated_at
  before update on public.nurse_profiles
  for each row execute function app_private.set_updated_at();

-- الملف المهني للممرض فقط
create or replace function app_private.validate_nurse_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_kind public.provider_kind;
begin
  select p.kind into v_kind from public.providers p where p.id = new.provider_id;
  if v_kind is distinct from 'nurse' then
    raise exception 'الملف المهني للممرضين فقط' using errcode = '23514';
  end if;

  if new.avatar_path is not null
     and split_part(new.avatar_path, '/', 1) <> (
       select p.profile_id::text from public.providers p where p.id = new.provider_id
     ) then
    raise exception 'مسار الصورة يجب أن يبدأ بمعرّف صاحبها' using errcode = '23514';
  end if;

  if tg_op = 'UPDATE' and new.verification_status <> old.verification_status
     and not app_private.is_super_admin()
     and not (old.verification_status = 'unverified' and new.verification_status = 'pending') then
    raise exception 'التحقق من الممرض يحتاج صلاحية' using errcode = '42501';
  end if;

  if new.verification_status = 'verified' and tg_op = 'UPDATE'
     and new.verification_status <> old.verification_status then
    new.verified_at := now();
    new.verified_by := auth.uid();
  end if;

  return new;
end;
$$;

drop trigger if exists nurse_profiles_validate on public.nurse_profiles;
create trigger nurse_profiles_validate
  before insert or update on public.nurse_profiles
  for each row execute function app_private.validate_nurse_profile();

alter table public.nurse_profiles enable row level security;

-- بروفايل الممرض المعتمد يظهر للمرضى (اسم، خبرة، تقييم، سعر) — وهذا مقصود.
drop policy if exists nurse_profiles_select on public.nurse_profiles;
create policy nurse_profiles_select on public.nurse_profiles
  for select to authenticated
  using (app_private.can_manage_provider(provider_id) or app_private.provider_is_visible(provider_id));

drop policy if exists nurse_profiles_insert on public.nurse_profiles;
create policy nurse_profiles_insert on public.nurse_profiles
  for insert to authenticated
  with check (app_private.can_manage_provider(provider_id));

drop policy if exists nurse_profiles_update on public.nurse_profiles;
create policy nurse_profiles_update on public.nurse_profiles
  for update to authenticated
  using (app_private.can_manage_provider(provider_id))
  with check (app_private.can_manage_provider(provider_id));

-- ===================== 22_nurse_credentials.sql =====================
-- ============================================================================
-- 14 — مؤهلات الممرض وتراخيصه
-- الترخيص ورقمه وجهة إصداره لا يظهران للمرضى؛ يظهر منهما فقط أن الممرض
-- «موثّق». الوصول هنا لصاحب الملف، وموظفي مؤسسته، والمشرف العام.
-- document_id يُربط لاحقًا بجدول المستندات (المفتاح الأجنبي يُضاف في الملف 23).
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.nurse_credentials (
  id                  uuid primary key default gen_random_uuid(),
  provider_id         uuid not null references public.providers (id) on delete cascade,
  kind                public.qualification_kind not null,
  title               text not null check (char_length(btrim(title)) between 2 and 200),
  issuer              text check (issuer is null or char_length(issuer) <= 200),
  reference_number    text check (reference_number is null or char_length(reference_number) <= 80),
  issued_on           date,
  expires_on          date,
  document_id         uuid,
  verification_status public.verification_status not null default 'unverified',
  verified_at         timestamptz,
  verified_by         uuid references public.profiles (id) on delete set null,
  notes               text check (notes is null or char_length(notes) <= 500),
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  constraint nurse_credentials_dates check (expires_on is null or issued_on is null or expires_on > issued_on)
);

comment on table public.nurse_credentials is
  'تراخيص ومؤهلات الممرض. لا تُعرض للمرضى؛ يكفي شارة «موثّق» في بروفايله.';

create index if not exists nurse_credentials_provider_idx on public.nurse_credentials (provider_id);
create unique index if not exists nurse_credentials_reference_key
  on public.nurse_credentials (kind, lower(reference_number)) where reference_number is not null;

drop trigger if exists nurse_credentials_set_updated_at on public.nurse_credentials;
create trigger nurse_credentials_set_updated_at
  before update on public.nurse_credentials
  for each row execute function app_private.set_updated_at();

create or replace function app_private.guard_nurse_credential()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' then
    if new.provider_id <> old.provider_id then
      raise exception 'لا يمكن نقل المؤهل إلى ممرض آخر' using errcode = '42501';
    end if;
    if new.verification_status <> old.verification_status
       and not app_private.is_super_admin()
       and not app_private.can_review_provider_service(old.provider_id) then
      raise exception 'التحقق من المؤهل يحتاج صلاحية' using errcode = '42501';
    end if;
    if new.verification_status <> old.verification_status then
      new.verified_at := now();
      new.verified_by := auth.uid();
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists nurse_credentials_guard on public.nurse_credentials;
create trigger nurse_credentials_guard
  before insert or update on public.nurse_credentials
  for each row execute function app_private.guard_nurse_credential();

alter table public.nurse_credentials enable row level security;

drop policy if exists nurse_credentials_select on public.nurse_credentials;
create policy nurse_credentials_select on public.nurse_credentials
  for select to authenticated
  using (app_private.can_manage_provider(provider_id) or app_private.can_review_provider_service(provider_id));

drop policy if exists nurse_credentials_insert on public.nurse_credentials;
create policy nurse_credentials_insert on public.nurse_credentials
  for insert to authenticated
  with check (app_private.can_manage_provider(provider_id));

drop policy if exists nurse_credentials_update on public.nurse_credentials;
create policy nurse_credentials_update on public.nurse_credentials
  for update to authenticated
  using (app_private.can_manage_provider(provider_id) or app_private.can_review_provider_service(provider_id))
  with check (app_private.can_manage_provider(provider_id) or app_private.can_review_provider_service(provider_id));

drop policy if exists nurse_credentials_delete on public.nurse_credentials;
create policy nurse_credentials_delete on public.nurse_credentials
  for delete to authenticated
  using (app_private.can_manage_provider(provider_id) and verification_status <> 'verified');

-- ===================== 23_documents.sql =====================
-- ============================================================================
-- 15 — المستندات الطبية
-- كل ملف يُرفع إلى مخزن خاص (bucket = documents)، ولا يُخزَّن هنا إلا مساره.
-- المسار يبدأ دائمًا بمعرّف صاحبه: <owner_profile_id>/<file>، وهذا ما تعتمد عليه
-- سياسات التخزين. لا يوجد رابط عام لأي ملف؛ القراءة بروابط موقّعة قصيرة العمر.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.documents (
  id                uuid primary key default gen_random_uuid(),
  owner_profile_id  uuid not null references public.profiles (id) on delete cascade,
  institution_id    uuid references public.institutions (id) on delete set null,
  booking_id        uuid references public.bookings (id) on delete set null,
  document_type     public.document_type not null,
  storage_bucket    text not null default 'documents' check (storage_bucket = 'documents'),
  storage_path      text not null check (storage_path ~ '^[0-9a-f-]{36}/[A-Za-z0-9._-]{1,120}$'),
  mime_type         text not null check (mime_type in (
                      'application/pdf', 'image/jpeg', 'image/png', 'image/heic', 'image/webp'
                    )),
  byte_size         bigint not null check (byte_size between 1 and 26214400),
  status            public.document_status not null default 'pending',
  reviewed_by       uuid references public.profiles (id) on delete set null,
  reviewed_at       timestamptz,
  review_note       text check (review_note is null or char_length(review_note) <= 500),
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),
  unique (storage_bucket, storage_path)
);

comment on table public.documents is
  'بيانات المستندات فقط. الملف نفسه في bucket خاص، والوصول عبر رابط موقّع بعد فحص RLS.';

create index if not exists documents_owner_idx on public.documents (owner_profile_id, created_at desc);
create index if not exists documents_institution_idx on public.documents (institution_id) where institution_id is not null;
create index if not exists documents_booking_idx on public.documents (booking_id) where booking_id is not null;

drop trigger if exists documents_set_updated_at on public.documents;
create trigger documents_set_updated_at
  before update on public.documents
  for each row execute function app_private.set_updated_at();

-- من يقرأ مستندًا؟ صاحبه، أو موظف المؤسسة التابع لها، أو الطرف المعالج في الحجز،
-- أو المشرف العام.
create or replace function app_private.can_read_document(p_document public.documents)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    p_document.owner_profile_id = auth.uid()
    or app_private.is_super_admin()
    or (p_document.institution_id is not null and app_private.is_staff_of(p_document.institution_id))
    or (
      p_document.booking_id is not null
      and exists (
        select 1 from public.bookings b
        where b.id = p_document.booking_id
          and app_private.can_manage_provider(b.provider_id)
      )
    )
$$;

create or replace function app_private.can_review_document(p_institution uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select app_private.is_super_admin()
    or (p_institution is not null and app_private.is_staff_of(p_institution))
$$;

grant execute on function
  app_private.can_read_document(public.documents),
  app_private.can_review_document(uuid)
to authenticated, service_role;

-- ---------------------------------------------------------------------------
-- تجهيز المستند وحمايته
-- ---------------------------------------------------------------------------
create or replace function app_private.prepare_document()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_booking public.bookings%rowtype;
begin
  if new.storage_path not like new.owner_profile_id::text || '/%' then
    raise exception 'مسار الملف يجب أن يبدأ بمعرّف صاحبه' using errcode = '23514';
  end if;

  if new.booking_id is not null then
    select * into v_booking from public.bookings b where b.id = new.booking_id;
    if not found then
      raise exception 'الحجز غير موجود' using errcode = '23503';
    end if;
    if v_booking.patient_id <> new.owner_profile_id
       and not app_private.can_manage_provider(v_booking.provider_id) then
      raise exception 'لا يمكنك إرفاق مستند بحجز لست طرفًا فيه' using errcode = '42501';
    end if;
    new.institution_id := v_booking.institution_id;
  end if;

  if tg_op = 'INSERT' then
    if not app_private.can_review_document(new.institution_id) then
      new.status := 'pending';
      new.reviewed_by := null;
      new.reviewed_at := null;
      new.review_note := null;
    end if;
    return new;
  end if;

  if (new.status <> old.status
      or new.reviewed_by is distinct from old.reviewed_by
      or new.review_note is distinct from old.review_note)
     and not app_private.can_review_document(old.institution_id) then
    raise exception 'مراجعة المستند تحتاج صلاحية المراجع' using errcode = '42501';
  end if;

  if new.owner_profile_id <> old.owner_profile_id
     or new.storage_path <> old.storage_path
     or new.storage_bucket <> old.storage_bucket then
    raise exception 'لا يمكن نقل المستند أو تغيير صاحبه' using errcode = '42501';
  end if;

  if new.status <> old.status then
    new.reviewed_at := now();
    new.reviewed_by := auth.uid();
  end if;

  return new;
end;
$$;

drop trigger if exists documents_guard on public.documents;
create trigger documents_guard
  before insert or update on public.documents
  for each row execute function app_private.prepare_document();

alter table public.documents enable row level security;

drop policy if exists documents_select on public.documents;
create policy documents_select on public.documents
  for select to authenticated
  using (app_private.can_read_document(documents));

drop policy if exists documents_insert on public.documents;
create policy documents_insert on public.documents
  for insert to authenticated
  with check (owner_profile_id = auth.uid());

drop policy if exists documents_update on public.documents;
create policy documents_update on public.documents
  for update to authenticated
  using (app_private.can_review_document(institution_id))
  with check (app_private.can_review_document(institution_id));

drop policy if exists documents_delete on public.documents;
create policy documents_delete on public.documents
  for delete to authenticated
  using (owner_profile_id = auth.uid() and status = 'pending');

-- ---------------------------------------------------------------------------
-- ربط المؤهلات بالمستندات (المفتاح الأجنبي بعد إنشاء الجدولين)
-- ---------------------------------------------------------------------------
do $$
begin
  if not exists (select 1 from pg_constraint where conname = 'nurse_credentials_document_fk') then
    alter table public.nurse_credentials
      add constraint nurse_credentials_document_fk
      foreign key (document_id) references public.documents (id) on delete set null;
  end if;
end $$;

-- ===================== 24_storage_documents.sql =====================
-- ============================================================================
-- 24 — المخازن الخاصة: مستندات وصور شخصية
-- bucket باسم documents للمستندات الطبية، وbucket باسم avatars لصور الممرضين.
-- الاثنان خاصان (public = false): لا رابط عام لأي ملف، والقراءة عبر رابط موقّع
-- بعد فحص الصلاحية في قاعدة البيانات.
-- إن ظهر خطأ في إنشاء الـbucket من محرّر SQL، أنشئه من الواجهة بنفس الاسم
-- وبنفس الإعدادات (Private) ثم أعد تشغيل هذا الملف.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'documents', 'documents', false, 26214400,
  array['application/pdf', 'image/jpeg', 'image/png', 'image/heic', 'image/webp']
)
on conflict (id) do update
  set public = false,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'avatars', 'avatars', false, 5242880,
  array['image/jpeg', 'image/png', 'image/heic', 'image/webp']
)
on conflict (id) do update
  set public = false,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- ------------------------------- المستندات -------------------------------
drop policy if exists documents_objects_insert on storage.objects;
create policy documents_objects_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'documents'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists documents_objects_select on storage.objects;
create policy documents_objects_select on storage.objects
  for select to authenticated
  using (
    bucket_id = 'documents'
    and (
      (storage.foldername(name))[1] = auth.uid()::text
      or exists (
        select 1 from public.documents d
        where d.storage_bucket = storage.objects.bucket_id
          and d.storage_path = storage.objects.name
          and app_private.can_read_document(d)
      )
    )
  );

drop policy if exists documents_objects_delete on storage.objects;
create policy documents_objects_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'documents'
    and (storage.foldername(name))[1] = auth.uid()::text
    and not exists (
      select 1 from public.documents d
      where d.storage_bucket = storage.objects.bucket_id
        and d.storage_path = storage.objects.name
        and d.status <> 'pending'
    )
  );

-- ------------------------------ الصور الشخصية ------------------------------
-- كل مستخدم يرفع في مجلده فقط: <profile_id>/avatar.jpg
-- القراءة متاحة للمسجّلين لأن الصورة تظهر في بروفايل الممرض داخل التطبيق.
drop policy if exists avatars_objects_insert on storage.objects;
create policy avatars_objects_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists avatars_objects_update on storage.objects;
create policy avatars_objects_update on storage.objects
  for update to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  )
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists avatars_objects_select on storage.objects;
create policy avatars_objects_select on storage.objects
  for select to authenticated
  using (bucket_id = 'avatars');

drop policy if exists avatars_objects_delete on storage.objects;
create policy avatars_objects_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- ===================== 25_notifications.sql =====================
-- ============================================================================
-- 25 — سجلات الإشعارات
-- صف لكل إشعار يُرسل (داخل التطبيق، أو Push لاحقًا).
-- لا نص طبي حر هنا: يُخزَّن مفتاح ترجمة (title_key) ومعاملات (body_params)،
-- فيُبنى النص في التطبيق بلغة المستخدم، ولا يظهر أي تفصيل طبي في إشعار Push.
-- الكتابة من الخادم فقط (service_role)؛ المستخدم يقرأ ويعلّم كمقروء.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.notifications (
  id           uuid primary key default gen_random_uuid(),
  profile_id   uuid not null references public.profiles (id) on delete cascade,
  channel      public.notification_channel not null default 'in_app',
  status       public.notification_status not null default 'pending',
  category     text not null check (category ~ '^[a-z_]{3,40}(\.[a-z_]{3,40})?$'),
  title_key    text not null check (title_key ~ '^[a-z][a-zA-Z0-9]{2,60}$'),
  body_params  jsonb not null default '{}'::jsonb,
  booking_id   uuid references public.bookings (id) on delete cascade,
  entity_type  text,
  entity_id    uuid,
  sent_at      timestamptz,
  read_at      timestamptz,
  created_at   timestamptz not null default now()
);

create index if not exists notifications_profile_idx on public.notifications (profile_id, created_at desc);
create index if not exists notifications_unread_idx
  on public.notifications (profile_id) where read_at is null;

comment on table public.notifications is
  'إشعارات بلا نص طبي حر: مفتاح ترجمة + معاملات. تُكتب من الخادم، ويقرأها صاحبها.';

alter table public.notifications enable row level security;

drop policy if exists notifications_select on public.notifications;
create policy notifications_select on public.notifications
  for select to authenticated
  using (profile_id = auth.uid() or app_private.is_super_admin());

-- الإرسال: الخادم (service_role) أو من يملك صلاحية الإرسال في لوحة الإدارة
drop policy if exists notifications_insert on public.notifications;
create policy notifications_insert on public.notifications
  for insert to authenticated
  with check (app_private.has_permission('notifications.send'));

drop policy if exists notifications_update_own on public.notifications;
create policy notifications_update_own on public.notifications
  for update to authenticated
  using (profile_id = auth.uid())
  with check (profile_id = auth.uid());

-- المستخدم يعلّم الإشعار كمقروء فقط، ولا يغيّر محتواه أو حالته.
create or replace function app_private.guard_notification_update()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if app_private.is_super_admin() then
    return new;
  end if;
  if new.profile_id <> old.profile_id
     or new.channel <> old.channel
     or new.category <> old.category
     or new.title_key <> old.title_key
     or new.body_params is distinct from old.body_params
     or new.status <> old.status
     or new.booking_id is distinct from old.booking_id then
    raise exception 'يمكن تعليم الإشعار كمقروء فقط' using errcode = '42501';
  end if;
  return new;
end;
$$;

drop trigger if exists notifications_guard_update on public.notifications;
create trigger notifications_guard_update
  before update on public.notifications
  for each row execute function app_private.guard_notification_update();

-- ===================== 26_complaints.sql =====================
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

-- ===================== 27_reviews.sql =====================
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

-- ===================== 28_audit_logs.sql =====================
-- ============================================================================
-- 17 — سجل التغييرات (Audit log)
-- صف لكل إنشاء/تعديل/حذف على الجداول الحساسة: من فعلها، وفي أي مؤسسة،
-- وماذا كان قبلها وبعدها. السجل للقراءة فقط ولا يمكن تعديله أو حذفه.
-- يُكتب من مُشغّلات (triggers) بصلاحية داخلية، لا من التطبيق.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.audit_logs (
  id               bigint generated always as identity primary key,
  actor_profile_id uuid,
  actor_role       text,
  institution_id   uuid,
  action           text not null check (action in ('insert', 'update', 'delete')),
  entity_type      text not null,
  entity_id        uuid,
  before_data      jsonb,
  after_data       jsonb,
  created_at       timestamptz not null default now()
);

comment on table public.audit_logs is
  'سجل تدقيق غير قابل للتعديل. institution_id قد يكون فارغًا لعمليات المنصة العامة.';

create index if not exists audit_logs_created_idx on public.audit_logs (created_at desc);
create index if not exists audit_logs_institution_idx on public.audit_logs (institution_id, created_at desc);
create index if not exists audit_logs_entity_idx on public.audit_logs (entity_type, entity_id);

create or replace function app_private.audit_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_new         jsonb;
  v_old         jsonb;
  v_institution uuid;
  v_entity      uuid;
  v_action      text;
begin
  if tg_op = 'INSERT' then
    v_new := to_jsonb(new);
    v_action := 'insert';
  elsif tg_op = 'UPDATE' then
    v_new := to_jsonb(new);
    v_old := to_jsonb(old);
    v_action := 'update';
  else
    v_old := to_jsonb(old);
    v_action := 'delete';
  end if;

  v_entity := coalesce((v_new ->> 'id')::uuid, (v_old ->> 'id')::uuid);
  v_institution := coalesce(
    (v_new ->> 'institution_id')::uuid,
    (v_old ->> 'institution_id')::uuid,
    case when tg_table_name = 'institutions' then v_entity else null end
  );

  insert into public.audit_logs (
    actor_profile_id, actor_role, institution_id, action, entity_type, entity_id, before_data, after_data
  ) values (
    auth.uid(), current_user, v_institution, v_action, tg_table_name, v_entity, v_old, v_new
  );

  return null;
end;
$$;

do $$
declare
  t text;
begin
  foreach t in array array[
    'institutions', 'user_roles', 'role_permissions', 'providers', 'provider_services',
    'provider_pricing', 'commission_rules', 'bookings', 'documents',
    'patient_profiles', 'patient_addresses', 'nurse_profiles', 'nurse_credentials',
    'complaints', 'reviews'
  ] loop
    execute format('drop trigger if exists %I_audit on public.%I', t, t);
    execute format(
      'create trigger %I_audit after insert or update or delete on public.%I
         for each row execute function app_private.audit_change()', t, t);
  end loop;
end $$;

alter table public.audit_logs enable row level security;

drop policy if exists audit_logs_select on public.audit_logs;
create policy audit_logs_select on public.audit_logs
  for select to authenticated
  using (
    app_private.is_super_admin()
    or (institution_id is not null and app_private.is_staff_of(institution_id))
  );

-- ===================== 29_seed_service_catalog.sql =====================
-- ============================================================================
-- 18 — بيانات الكتالوج الأولية
-- فئات وخدمات تمريضية أساسية، بلا أي أسعار (السعر يحدده كل مقدّم خدمة).
-- الاسم العربي والإنجليزي إلزاميان؛ الفرنسية والإسبانية والألمانية تُترك فارغة
-- ويظهر التطبيق العربي أو الإنجليزي بدلًا منها إلى أن تُترجم.
-- لا تُحذف صفوف موجودة ولا تُعدّل: تُضاف المفقودة فقط.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

insert into public.service_categories (code, name_ar, name_en, sort_order)
values
  ('nursing_care',  'رعاية تمريضية',   'Nursing care',    10),
  ('injections',    'حقن ومحاليل',     'Injections and IV', 20),
  ('wound_care',    'العناية بالجروح', 'Wound care',      30),
  ('elderly_care',  'رعاية كبار السن', 'Elderly care',    40),
  ('post_surgery',  'ما بعد العمليات', 'Post-surgery care', 50),
  ('pediatric',     'تمريض أطفال',     'Pediatric nursing', 60),
  ('samples',       'سحب عينات',       'Sample collection', 70)
on conflict (code) do nothing;

insert into public.services
  (category_id, code, name_ar, name_en, description_ar, default_duration_minutes, requires_document, sort_order)
values
  ((select id from public.service_categories where code = 'wound_care'),
   'wound_dressing', 'تغيير ضماد', 'Wound dressing change',
   'تنظيف الجرح وتغيير الضماد بمواد معقمة.', 45, false, 10),

  ((select id from public.service_categories where code = 'injections'),
   'iv_therapy', 'تركيب محلول وريدي', 'IV fluid administration',
   'تركيب كانيولا ومحلول وريدي ومتابعة التسريب.', 60, true, 20),

  ((select id from public.service_categories where code = 'injections'),
   'im_injection', 'حقن عضلي', 'Intramuscular injection',
   'إعطاء حقنة عضلية بوصفة طبية.', 20, true, 30),

  ((select id from public.service_categories where code = 'injections'),
   'sc_injection', 'حقن تحت الجلد', 'Subcutaneous injection',
   'إعطاء حقنة تحت الجلد (مثل الأنسولين).', 20, true, 40),

  ((select id from public.service_categories where code = 'nursing_care'),
   'vitals_monitoring', 'قياس العلامات الحيوية', 'Vital signs monitoring',
   'قياس الضغط والنبض والحرارة والسكر وتسجيلها.', 30, false, 50),

  ((select id from public.service_categories where code = 'nursing_care'),
   'catheter_care', 'العناية بالقسطرة', 'Urinary catheter care',
   'تركيب أو تغيير أو تنظيف قسطرة بولية.', 45, true, 60),

  ((select id from public.service_categories where code = 'nursing_care'),
   'ng_tube', 'تركيب أنبوب تغذية', 'Nasogastric tube insertion',
   'تركيب أنبوب تغذية أنفي معدي والتحقق من موضعه.', 45, true, 70),

  ((select id from public.service_categories where code = 'post_surgery'),
   'post_op_care', 'رعاية بعد عملية', 'Post-operative care',
   'متابعة الجرح والعلامات الحيوية والأدوية بعد العملية.', 120, true, 80),

  ((select id from public.service_categories where code = 'elderly_care'),
   'elderly_daily_care', 'رعاية يومية لكبار السن', 'Daily elderly care',
   'مساعدة في النظافة والحركة والأدوية اليومية.', 240, false, 90),

  ((select id from public.service_categories where code = 'samples'),
   'blood_sample', 'سحب عينة دم', 'Blood sample collection',
   'سحب عينة دم منزلية لتسليمها للمعمل.', 20, true, 100),

  ((select id from public.service_categories where code = 'pediatric'),
   'pediatric_care', 'رعاية تمريضية للأطفال', 'Pediatric nursing care',
   'رعاية تمريضية منزلية للأطفال مع متابعة الوالدين.', 90, false, 110),

  ((select id from public.service_categories where code = 'nursing_care'),
   'medication_administration', 'إعطاء أدوية', 'Medication administration',
   'إعطاء الأدوية في مواعيدها ومتابعة الأعراض.', 30, true, 120)
on conflict (code) do nothing;

-- ---------------------------------------------------------------------------
-- المستلزمات وأماكن التقديم والمؤهل المطلوب لكل خدمة
-- تُملأ فقط إن كانت فارغة، فلا تُلغي أي تعديل لاحق من لوحة الإدارة.
-- ---------------------------------------------------------------------------
update public.services s
set supplies_required = v.supplies,
    service_locations = v.locations,
    required_credential_kind = v.credential
from (values
  ('wound_dressing',            array['قفازات','شاش معقم','محلول مطهر','لاصق طبي'],
                                array['home','center']::public.service_location[], 'license'::public.qualification_kind),
  ('iv_therapy',                array['قفازات','كانيولا','محلول وريدي','مطهر'],
                                array['home','center','hospital']::public.service_location[], 'license'::public.qualification_kind),
  ('im_injection',              array['قفازات','سرنجة','مطهر'],
                                array['home','center']::public.service_location[], 'license'::public.qualification_kind),
  ('sc_injection',              array['قفازات','سرنجة','مطهر'],
                                array['home','center']::public.service_location[], 'license'::public.qualification_kind),
  ('vitals_monitoring',         array['جهاز ضغط','ترمومتر'],
                                array['home','center']::public.service_location[], null),
  ('catheter_care',             array['قفازات','قسطرة','كيس تجميع','مطهر'],
                                array['home','center']::public.service_location[], 'license'::public.qualification_kind),
  ('ng_tube',                   array['قفازات','أنبوب تغذية','سرنجة'],
                                array['home','center']::public.service_location[], 'license'::public.qualification_kind),
  ('post_op_care',              array['قفازات','شاش','مطهر','ترمومتر'],
                                array['home','center']::public.service_location[], 'license'::public.qualification_kind),
  ('elderly_daily_care',        array['قفازات'],
                                array['home']::public.service_location[], null),
  ('blood_sample',              array['قفازات','سرنجة','أنابيب عينة','مطهر'],
                                array['home','center']::public.service_location[], 'license'::public.qualification_kind),
  ('pediatric_care',            array['قفازات','ترمومتر'],
                                array['home']::public.service_location[], null),
  ('medication_administration', array['قفازات','مطهر'],
                                array['home','center']::public.service_location[], 'license'::public.qualification_kind)
) as v(code, supplies, locations, credential)
where s.code = v.code
  and s.supplies_required = '{}'::text[];

-- ===================== 30_grants.sql =====================
-- ============================================================================
-- 19 — صلاحيات الوصول (GRANT)
-- RLS وحدها لا تكفي: الدور يجب أن يملك GRANT على الجدول أصلًا.
-- anon (غير المسجّل) لا يملك أي وصول لأي جدول.
-- authenticated يملك الوصول، ثم تُصفّيه سياسات RLS.
-- سجل التدقيق: قراءة فقط، لا تعديل ولا حذف لأحد.
-- أعِد تشغيل هذا الملف بعد إضافة جداول جديدة في مرحلة لاحقة.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

revoke all on all tables in schema public from anon;

grant select, insert, update, delete on all tables in schema public to authenticated;
grant usage, select on all sequences in schema public to authenticated;

-- سجل التدقيق للقراءة فقط.
revoke insert, update, delete on public.audit_logs from authenticated;
grant select on public.audit_logs to authenticated;

-- service_role يُستخدم من الخادم فقط ولا يخضع لـ RLS.
grant all on all tables in schema public to service_role;
grant all on all sequences in schema public to service_role;

grant execute on all functions in schema app_private to authenticated, service_role;

-- ===================== 31_patient_consent.sql =====================
-- ============================================================================
-- 31 — موافقة المريض على مشاركة بياناته الطبية
-- البيانات الطبية (الحساسة) لا تُقرأ من الممرض المعالج إلا بموافقة صريحة.
-- بلا موافقة: صاحبها والمشرف العام فقط.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

alter table public.patient_profiles
  add column if not exists medical_share_consent boolean not null default false;

alter table public.patient_profiles
  add column if not exists consent_updated_at timestamptz;

comment on column public.patient_profiles.medical_share_consent is
  'موافقة صريحة على إظهار الحقول الطبية للممرض المعالج في حجز قائم.';

-- قراءة صف الملف الطبي الكامل: صاحبه أو المشرف العام فقط.
-- الطاقم المعيَّن يقرأ الحقول الدنيا عبر public.booking_patient_medical().
create or replace function app_private.can_read_patient_medical(p_patient uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select p_patient = auth.uid() or app_private.is_super_admin()
$$;

-- ملاحظة أمنية: هذه الدالة لم تعد تفتح قراءة الصف الكامل؛ سياسة الجدول تسمح
-- لصاحبه والمشرف العام فقط، والطاقم المعيَّن يقرأ الحقول الدنيا عبر
-- public.booking_patient_medical().

-- الموافقة تُسجَّل بوقتها كلما تغيّرت.
create or replace function app_private.track_medical_consent()
returns trigger
language plpgsql
as $$
begin
  if new.medical_share_consent is distinct from old.medical_share_consent then
    new.consent_updated_at := now();
  end if;
  return new;
end;
$$;

drop trigger if exists patient_profiles_consent on public.patient_profiles;
create trigger patient_profiles_consent
  before update on public.patient_profiles
  for each row execute function app_private.track_medical_consent();

grant execute on function app_private.can_read_patient_medical(uuid) to authenticated, service_role;

-- ===================== 32_institution_structure.sql =====================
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

-- ===================== 33_search_and_matching.sql =====================
-- ============================================================================
-- 33 — البحث والمطابقة (المرحلة 10)
-- provider_locations: موقع تقديم الخدمة لكل ممرض (يستخدمه البحث بالمسافة).
-- search_providers: دالة واحدة تُرجع الممرضين المتاحين لخدمة معينة مع السعر
-- الحالي والتقييم وعدد المراجعات والمسافة وأسباب المطابقة.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.provider_locations (
  provider_id uuid primary key references public.providers (id) on delete cascade,
  latitude    double precision not null check (latitude between -90 and 90),
  longitude   double precision not null check (longitude between -180 and 180),
  city        text check (city is null or char_length(city) <= 80),
  updated_at  timestamptz not null default now()
);

comment on table public.provider_locations is
  'موقع مقدّم الخدمة لتقدير المسافة في البحث. يُحدَّث من التطبيق لاحقًا عبر خريطة.';

alter table public.provider_locations enable row level security;

drop policy if exists provider_locations_select on public.provider_locations;
create policy provider_locations_select on public.provider_locations
  for select to authenticated
  using (true);

drop policy if exists provider_locations_write on public.provider_locations;
create policy provider_locations_write on public.provider_locations
  for all to authenticated
  using (app_private.owns_provider(provider_id) or app_private.is_super_admin())
  with check (app_private.owns_provider(provider_id) or app_private.is_super_admin());

-- مسافة تقريبية بالكيلومترات بين نقطتين (haversine).
create or replace function app_private.distance_km(
  p_lat1 double precision,
  p_lon1 double precision,
  p_lat2 double precision,
  p_lon2 double precision
)
returns double precision
language sql
immutable
as $$
  select 6371 * 2 * asin(
    sqrt(
      power(sin(radians(p_lat2 - p_lat1) / 2), 2)
      + cos(radians(p_lat1)) * cos(radians(p_lat2))
        * power(sin(radians(p_lon2 - p_lon1) / 2), 2)
    )
  )
$$;

create or replace function public.search_providers(
  p_service          uuid default null,
  p_max_price_minor  integer default null,
  p_min_rating       numeric default null,
  p_location         public.service_location default null,
  p_lat              double precision default null,
  p_lon              double precision default null,
  p_max_distance_km  double precision default null,
  p_sort             text default 'best',
  p_limit            integer default 30
)
returns table (
  provider_id       uuid,
  display_name      text,
  headline          text,
  price_minor       integer,
  currency          text,
  rating            numeric,
  reviews_count     integer,
  distance_km       double precision,
  is_verified       boolean,
  has_availability  boolean,
  match_score       numeric,
  match_reasons     text[]
)
language sql
stable
security definer
set search_path = ''
as $$
  with base as (
    select
      p.id as provider_id,
      p.display_name,
      p.headline,
      np.verification_status = 'verified' as is_verified,
      pr.amount_minor as price_minor,
      pr.currency,
      coalesce(r.rating, 0)::numeric as rating,
      coalesce(r.reviews_count, 0) as reviews_count,
      case
        when p_lat is not null and p_lon is not null and loc.latitude is not null
          then app_private.distance_km(p_lat, p_lon, loc.latitude, loc.longitude)
        else null
      end as distance_km,
      exists (
        select 1 from public.availability_rules ar
        where ar.provider_id = p.id and ar.is_active
      ) as has_availability
    from public.providers p
    left join public.nurse_profiles np on np.provider_id = p.id
    left join public.provider_locations loc on loc.provider_id = p.id
    left join lateral (
      select pp.amount_minor, pp.currency
      from public.provider_pricing pp
      join public.provider_services ps on ps.id = pp.provider_service_id
      where ps.provider_id = p.id
        and ps.is_active
        and (p_service is null or ps.service_id = p_service)
        and pp.effective_to is null
      order by pp.amount_minor
      limit 1
    ) pr on true
    left join lateral (
      select avg(rv.rating)::numeric as rating, count(*)::integer as reviews_count
      from public.reviews rv
      join public.bookings b on b.id = rv.booking_id
      where b.provider_id = p.id
    ) r on true
    where p.kind = 'nurse'
      and p.status = 'approved'
      and p.is_accepting_bookings
      and (p_service is null or pr.amount_minor is not null)
      and (p_max_price_minor is null or pr.amount_minor <= p_max_price_minor)
      and (p_min_rating is null or coalesce(r.rating, 0) >= p_min_rating)
      and (
        p_location is null
        or exists (
          select 1 from public.provider_services ps2
          join public.services s2 on s2.id = ps2.service_id
          where ps2.provider_id = p.id
            and ps2.is_active
            and (p_service is null or ps2.service_id = p_service)
            and p_location = any (s2.service_locations)
        )
      )
  ), scored as (
    select
      base.*,
      (
        (case when base.is_verified then 2 else 0 end)
        + (case when base.has_availability then 1 else 0 end)
        + (case when base.reviews_count > 0 then 1 else 0 end)
        + coalesce(base.rating, 0) / 5
      )::numeric as score
    from base
    where (p_max_distance_km is null or base.distance_km is null
           or base.distance_km <= p_max_distance_km)
  )
  select
    scored.provider_id,
    scored.display_name,
    scored.headline,
    scored.price_minor,
    scored.currency,
    scored.rating,
    scored.reviews_count,
    scored.distance_km,
    scored.is_verified,
    scored.has_availability,
    scored.score as match_score,
    array_remove(array[
      case when scored.is_verified then 'verified' end,
      case when scored.has_availability then 'has_availability' end,
      case when scored.reviews_count > 0 then 'rated' end,
      case when scored.distance_km is not null and scored.distance_km <= 5 then 'nearby' end,
      case when scored.price_minor is not null then 'has_price' end
    ], null) as match_reasons
  from scored
  order by
    case when p_sort = 'price' then scored.price_minor end asc nulls last,
    case when p_sort = 'rating' then scored.rating end desc,
    case when p_sort = 'distance' then scored.distance_km end asc nulls last,
    scored.score desc,
    scored.reviews_count desc
  limit greatest(1, least(coalesce(p_limit, 30), 100));
$$;

grant select on public.provider_locations to authenticated;
-- صلاحية تنفيذ search_providers تُمنح في الملف 36 بعد النسخة النهائية من الدالة
-- (النسخة هناك تضيف فلترة المنطقة)، حتى لا يحدث تحميل زائد على الاسم.

-- ===================== 34_variable_commission.sql =====================
-- ============================================================================
-- 34 — عمولة متغيرة يديرها الأدمن (قرار المالك)
-- لا توجد نسبة افتراضية معتمدة. العمولة تُحسب من قاعدة تنطبق على الحجز:
--   1) اتفاق خاص بمقدّم خدمة معيّن (provider_id)
--   2) قاعدة مؤسسة (institution_id)
--   3) قاعدة نوع مقدّم الخدمة (provider_kind)
--   4) قاعدة المنصة العامة (scope = platform)
--   5) لا قاعدة → صفر عمولة (وليس 15% أو أي رقم مفترض)
-- الأخص يفوز، ثم الأحدث بتاريخ البداية. الحجز ينسخ القيم في لقطة ثابتة،
-- فلا تتغيّر عمولة حجز قديم عند تعديل القواعد.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

-- اتفاق خاص بمقدّم خدمة أو بنوع مقدّم الخدمة
do $$
begin
  if not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'commission_rules' and column_name = 'provider_id'
  ) then
    alter table public.commission_rules add column provider_id uuid references public.providers (id) on delete cascade;
  end if;

  if not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'commission_rules' and column_name = 'provider_kind'
  ) then
    alter table public.commission_rules add column provider_kind public.provider_kind;
  end if;

  if not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'commission_rules' and column_name = 'label'
  ) then
    alter table public.commission_rules add column label text;
  end if;
end $$;

comment on column public.commission_rules.provider_id is
  'اتفاق خاص مع مقدّم خدمة معيّن. الأخص في التطبيق ويفوز على قاعدة المؤسسة والمنصة.';
comment on column public.commission_rules.provider_kind is
  'قاعدة لكل ممرض أو لكل مؤسسة. تُستخدم عند عدم وجود قاعدة أخص.';
comment on column public.commission_rules.label is
  'وصف اختياري يظهر في شاشة الإدارة، مثل: اتفاق وكالة النور.';

-- قاعدة سارية واحدة فقط لكل نطاق في الوقت نفسه (أربعة فهارس جزئية، بلا أي تحويل enum)
drop index if exists public.commission_rules_active_key;

create unique index if not exists commission_rules_platform_active_key
  on public.commission_rules (coalesce(service_category_id, '00000000-0000-0000-0000-000000000000'::uuid))
  where effective_to is null
    and provider_id is null and institution_id is null and provider_kind is null;

create unique index if not exists commission_rules_institution_active_key
  on public.commission_rules (institution_id, coalesce(service_category_id, '00000000-0000-0000-0000-000000000000'::uuid))
  where effective_to is null and institution_id is not null;

create unique index if not exists commission_rules_provider_active_key
  on public.commission_rules (provider_id, coalesce(service_category_id, '00000000-0000-0000-0000-000000000000'::uuid))
  where effective_to is null and provider_id is not null;

create unique index if not exists commission_rules_kind_active_key
  on public.commission_rules (provider_kind, coalesce(service_category_id, '00000000-0000-0000-0000-000000000000'::uuid))
  where effective_to is null and provider_kind is not null;

-- النطاقات لا تختلط: اتفاق خاص لا يكون مع مؤسسة أو نوع، وقاعدة المنصة بلا أي منهما.
do $$
begin
  if exists (
    select 1 from pg_constraint
    where conrelid = 'public.commission_rules'::regclass
      and conname = 'commission_scope_check'
  ) then
    alter table public.commission_rules drop constraint commission_scope_check;
  end if;
end $$;

alter table public.commission_rules
  add constraint commission_scope_check check (
    (provider_id is not null and institution_id is null and provider_kind is null)
    or (institution_id is not null and provider_id is null and provider_kind is null
        and scope = 'institution')
    or (provider_kind is not null and provider_id is null and institution_id is null)
    or (provider_id is null and institution_id is null and provider_kind is null
        and scope = 'platform')
  );

-- قواعد المنصة ونوع مقدّم الخدمة والاتفاق الخاص يديرها المشرف العام فقط؛
-- قاعدة المؤسسة يستطيع موظف المؤسسة إدارتها.
drop policy if exists commission_rules_insert on public.commission_rules;
create policy commission_rules_insert on public.commission_rules
  for insert to authenticated
  with check (
    app_private.is_super_admin()
    or (scope = 'institution' and institution_id is not null
        and provider_id is null and provider_kind is null
        and app_private.is_staff_of(institution_id))
  );

drop policy if exists commission_rules_update on public.commission_rules;
create policy commission_rules_update on public.commission_rules
  for update to authenticated
  using (
    app_private.is_super_admin()
    or (scope = 'institution' and institution_id is not null
        and provider_id is null and provider_kind is null
        and app_private.is_staff_of(institution_id))
  )
  with check (
    app_private.is_super_admin()
    or (scope = 'institution' and institution_id is not null
        and provider_id is null and provider_kind is null
        and app_private.is_staff_of(institution_id))
  );

drop policy if exists commission_rules_delete on public.commission_rules;
create policy commission_rules_delete on public.commission_rules
  for delete to authenticated
  using (
    app_private.is_super_admin()
    or (scope = 'institution' and institution_id is not null
        and provider_id is null and provider_kind is null
        and app_private.is_staff_of(institution_id))
  );

-- ---------------------------------------------------------------------------
-- حلّ العمولة: الأخص يفوز، ثم الأحدث، وإلا صفر
-- ---------------------------------------------------------------------------
create or replace function app_private.resolve_commission(
  p_provider    uuid,
  p_institution uuid,
  p_category    uuid,
  p_at          timestamptz default now()
)
returns table (
  rule_id         uuid,
  rate_bps        integer,
  fixed_fee_minor bigint,
  currency        char(3)
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_kind public.provider_kind;
begin
  if p_provider is not null then
    select p.kind into v_kind from public.providers p where p.id = p_provider;
  end if;

  return query
  select cr.id, cr.rate_bps, cr.fixed_fee_minor, cr.currency
  from public.commission_rules cr
  where cr.effective_from <= p_at
    and (cr.effective_to is null or cr.effective_to > p_at)
    and (cr.service_category_id is null or cr.service_category_id = p_category)
    and (
      (cr.provider_id is not null and cr.provider_id = p_provider)
      or (cr.institution_id is not null and p_institution is not null
          and cr.institution_id = p_institution)
      or (cr.provider_kind is not null and v_kind is not null
          and cr.provider_kind = v_kind)
      or (cr.provider_id is null and cr.institution_id is null and cr.provider_kind is null)
    )
  order by
    case
      when cr.provider_id is not null then 4
      when cr.institution_id is not null then 3
      when cr.provider_kind is not null then 2
      else 1
    end desc,
    case when cr.service_category_id is not null then 1 else 0 end desc,
    cr.effective_from desc
  limit 1;
end $$;

comment on function app_private.resolve_commission is
  'أخص قاعدة عمولة سارية لمقدّم خدمة/مؤسسة/فئة في وقت معيّن، أو لا شيء (صفر عمولة).';

-- دالة للإدارة تعرض العمولة التي ستُطبَّق الآن على مقدّم خدمة (بلا كشف بيانات حجز).
create or replace function public.preview_commission(
  p_provider uuid,
  p_category uuid default null
)
returns table (
  rule_id         uuid,
  rate_bps        integer,
  fixed_fee_minor bigint,
  currency        char(3)
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_institution uuid;
begin
  if not app_private.is_super_admin() then
    raise exception 'معاينة العمولة متاحة للمشرف العام فقط' using errcode = '42501';
  end if;

  select p.institution_id into v_institution from public.providers p where p.id = p_provider;

  return query
  select * from app_private.resolve_commission(p_provider, v_institution, p_category, now());
end $$;

grant execute on function public.preview_commission(uuid, uuid) to authenticated;

-- ===================== 35_institution_directory.sql =====================
-- ============================================================================
-- 35 — دليل المؤسسات العام (قرار المالك)
-- المؤسسات المعتمدة (status = 'active') تظهر لكل مستخدم مسجّل ليتصفحها ويبحث فيها
-- ويرسل لها طلب خدمة. المؤسسات غير المعتمدة تبقى مرئية لأعضائها والمشرف العام فقط.
-- العزل بين المؤسسات لا يتغيّر: الظاهر هو الاسم والمدينة وعدد الفروع والممرضين.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

drop policy if exists institutions_select on public.institutions;
create policy institutions_select on public.institutions
  for select to authenticated
  using (
    app_private.is_super_admin()
    or app_private.is_member_of(id)
    or status = 'active'
  );

-- بحث في الدليل: أعمدة عامة فقط، والمعتمدة فقط.
create or replace function public.list_institutions(
  p_search text default null,
  p_type   public.institution_type default null,
  p_limit  integer default 50
)
returns table (
  id             uuid,
  name           text,
  type           public.institution_type,
  city           text,
  address_line   text,
  branches_count integer,
  nurses_count   integer,
  services_count integer
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    i.id,
    i.name,
    i.type,
    i.city,
    i.address_line,
    (select count(*)::integer from public.institution_branches b
      where b.institution_id = i.id and b.is_active),
    (select count(*)::integer from public.institution_nurses n
      where n.institution_id = i.id and n.is_active),
    (select count(*)::integer
       from public.provider_services ps
       join public.providers p on p.id = ps.provider_id
      where p.institution_id = i.id and ps.is_active)
  from public.institutions i
  where i.status = 'active'
    and (p_type is null or i.type = p_type)
    and (
      p_search is null
      or btrim(p_search) = ''
      or i.name ilike '%' || btrim(p_search) || '%'
      or coalesce(i.city, '') ilike '%' || btrim(p_search) || '%'
    )
  order by i.name
  limit greatest(1, least(coalesce(p_limit, 50), 100));
$$;

comment on function public.list_institutions is
  'دليل المؤسسات المعتمدة للمرضى: اسم ومدينة وأعداد فقط، بلا بيانات داخلية.';

grant execute on function public.list_institutions(text, public.institution_type, integer) to authenticated;

-- ===================== 36_nurse_service_areas.sql =====================
-- ============================================================================
-- 36 — منطقة عمل الممرض وخصوصية الموقع (قرار المالك)
-- الممرض يحدد محافظته ومدينته والأحياء التي يغطيها، ويعدّلها لاحقًا.
-- المنطقة وصف إداري عام (لا عنوان سكن): هي ما يظهر للمرضى في البحث.
-- إحداثيات الموقع (provider_locations) تبقى خاصة: لا تُقرأ إلا من صاحبها،
-- وتُستخدم فقط داخل search_providers لحساب مسافة تقريبية.
-- مشاركة الموقع الحالي تحتاج موافقة صريحة وقت تفعيل التوفر (consent_at).
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.nurse_service_areas (
  provider_id  uuid primary key references public.providers (id) on delete cascade,
  governorate  text not null check (char_length(btrim(governorate)) between 2 and 80),
  city         text not null check (char_length(btrim(city)) between 2 and 80),
  neighborhoods text[] not null default '{}'::text[],
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

comment on table public.nurse_service_areas is
  'منطقة عمل الممرض: محافظة ومدينة وأحياء. معلومة عامة وليست عنوان سكن.';

drop trigger if exists nurse_service_areas_set_updated_at on public.nurse_service_areas;
create trigger nurse_service_areas_set_updated_at
  before update on public.nurse_service_areas
  for each row execute function app_private.set_updated_at();

alter table public.nurse_service_areas enable row level security;

drop policy if exists nurse_service_areas_select on public.nurse_service_areas;
create policy nurse_service_areas_select on public.nurse_service_areas
  for select to authenticated
  using (true);

drop policy if exists nurse_service_areas_write on public.nurse_service_areas;
create policy nurse_service_areas_write on public.nurse_service_areas
  for all to authenticated
  using (app_private.owns_provider(provider_id) or app_private.is_super_admin())
  with check (app_private.owns_provider(provider_id) or app_private.is_super_admin());

-- ---------------------------------------------------------------------------
-- خصوصية الإحداثيات: لا قراءة لأحد غير صاحب الملف
-- ---------------------------------------------------------------------------
do $$
begin
  if not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'provider_locations' and column_name = 'shared_at'
  ) then
    alter table public.provider_locations add column shared_at timestamptz;
  end if;

  if not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'provider_locations' and column_name = 'consent_at'
  ) then
    alter table public.provider_locations add column consent_at timestamptz;
  end if;
end $$;

comment on column public.provider_locations.consent_at is
  'وقت موافقة الممرض على مشاركة موقعه الحالي عند تفعيل التوفر.';

drop policy if exists provider_locations_select on public.provider_locations;
create policy provider_locations_select on public.provider_locations
  for select to authenticated
  using (app_private.owns_provider(provider_id) or app_private.is_super_admin());

grant select, insert, update, delete on public.nurse_service_areas to authenticated;

-- ---------------------------------------------------------------------------
-- البحث: يعرض المنطقة والمسافة التقريبية فقط، ولا يكشف الإحداثيات أبدًا
-- ---------------------------------------------------------------------------
-- النسخ السابقة تُحذف: النسخة الحالية لا تقبل أي إحداثيات من العميل.
drop function if exists public.search_providers(
  uuid, integer, numeric, public.service_location, double precision,
  double precision, double precision, text, integer
);
drop function if exists public.search_providers(
  uuid, integer, numeric, public.service_location, double precision,
  double precision, double precision, text, integer, text, text
);

-- البحث: المسافة تُحسب على السيرفر من إحداثيات محفوظة (موقع الممرض + عنوان
-- المريض الافتراضي)، وتُعرض كنطاق تقريبي فقط: 0-2 أو 2-5 أو 5-10 أو +10 كم.
-- لا تُقبل إحداثيات من العميل، ولا يُرجع أي رقم مسافة دقيق ولا أي إحداثيات.
create or replace function public.search_providers(
  p_service          uuid default null,
  p_max_price_minor  integer default null,
  p_min_rating       numeric default null,
  p_location         public.service_location default null,
  p_max_band         text default null,
  p_sort             text default 'best',
  p_limit            integer default 30,
  p_governorate      text default null,
  p_city             text default null
)
returns table (
  provider_id       uuid,
  display_name      text,
  headline          text,
  price_minor       integer,
  currency          text,
  rating            numeric,
  reviews_count     integer,
  distance_band     text,
  is_verified       boolean,
  has_availability  boolean,
  match_score       numeric,
  match_reasons     text[],
  area_governorate  text,
  area_city         text
)
language sql
stable
security definer
set search_path = ''
as $$
  with origin as (
    -- عنوان المريض الافتراضي، من قاعدة البيانات لا من التطبيق.
    select pa.latitude, pa.longitude
    from public.patient_addresses pa
    where pa.patient_id = auth.uid()
      and pa.is_default
      and pa.latitude is not null
      and pa.longitude is not null
    limit 1
  ), base as (
    select
      p.id as provider_id,
      p.display_name,
      p.headline,
      np.verification_status = 'verified' as is_verified,
      pr.amount_minor as price_minor,
      pr.currency,
      coalesce(r.rating, 0)::numeric as rating,
      coalesce(r.reviews_count, 0) as reviews_count,
      case
        when o.latitude is not null and loc.latitude is not null
          then app_private.distance_km(o.latitude, o.longitude, loc.latitude, loc.longitude)
        else null
      end as distance_km,
      exists (
        select 1 from public.availability_rules ar
        where ar.provider_id = p.id and ar.is_active
      ) as has_availability,
      area.governorate as area_governorate,
      area.city as area_city
    from public.providers p
    left join origin o on true
    left join public.nurse_profiles np on np.provider_id = p.id
    left join public.provider_locations loc on loc.provider_id = p.id
    left join public.nurse_service_areas area on area.provider_id = p.id
    left join lateral (
      select pp.amount_minor, pp.currency
      from public.provider_pricing pp
      join public.provider_services ps on ps.id = pp.provider_service_id
      where ps.provider_id = p.id
        and ps.is_active
        and (p_service is null or ps.service_id = p_service)
        and pp.effective_to is null
      order by pp.amount_minor
      limit 1
    ) pr on true
    left join lateral (
      select avg(rv.rating)::numeric as rating, count(*)::integer as reviews_count
      from public.reviews rv
      join public.bookings b on b.id = rv.booking_id
      where b.provider_id = p.id
    ) r on true
    where p.kind = 'nurse'
      and p.status = 'approved'
      and p.is_accepting_bookings
      and (p_service is null or pr.amount_minor is not null)
      and (p_max_price_minor is null or pr.amount_minor <= p_max_price_minor)
      and (p_min_rating is null or coalesce(r.rating, 0) >= p_min_rating)
      and (p_governorate is null or btrim(p_governorate) = '' or area.governorate = p_governorate)
      and (p_city is null or btrim(p_city) = '' or area.city = p_city)
      and (
        p_location is null
        or exists (
          select 1 from public.provider_services ps2
          join public.services s2 on s2.id = ps2.service_id
          where ps2.provider_id = p.id
            and ps2.is_active
            and (p_service is null or ps2.service_id = p_service)
            and p_location = any (s2.service_locations)
        )
      )
  ), banded as (
    select
      base.*,
      case
        when base.distance_km is null then null
        when base.distance_km <= 2 then '0-2'
        when base.distance_km <= 5 then '2-5'
        when base.distance_km <= 10 then '5-10'
        else '10+'
      end as distance_band
    from base
  ), scored as (
    select
      banded.*,
      (
        (case when banded.is_verified then 2 else 0 end)
        + (case when banded.has_availability then 1 else 0 end)
        + (case when banded.reviews_count > 0 then 1 else 0 end)
        + coalesce(banded.rating, 0) / 5
      )::numeric as score
    from banded
    where (
      p_max_band is null
      or btrim(p_max_band) = ''
      or (p_max_band = '2' and banded.distance_band = '0-2')
      or (p_max_band = '5' and banded.distance_band in ('0-2', '2-5'))
      or (p_max_band = '10' and banded.distance_band in ('0-2', '2-5', '5-10'))
    )
  )
  select
    scored.provider_id,
    scored.display_name,
    scored.headline,
    scored.price_minor,
    scored.currency,
    scored.rating,
    scored.reviews_count,
    scored.distance_band,
    scored.is_verified,
    scored.has_availability,
    scored.score as match_score,
    array_remove(array[
      case when scored.is_verified then 'verified' end,
      case when scored.has_availability then 'has_availability' end,
      case when scored.reviews_count > 0 then 'rated' end,
      case when scored.distance_band in ('0-2', '2-5') then 'nearby' end,
      case when scored.price_minor is not null then 'has_price' end,
      case when scored.area_city is not null then 'in_area' end
    ], null) as match_reasons,
    scored.area_governorate,
    scored.area_city
  from scored
  order by
    case when p_sort = 'price' then scored.price_minor end asc nulls last,
    case when p_sort = 'rating' then scored.rating end desc,
    case when p_sort = 'distance' then scored.distance_band end asc nulls last,
    scored.score desc,
    scored.reviews_count desc
  limit greatest(1, least(coalesce(p_limit, 30), 100));
$$;

comment on function public.search_providers(
  uuid, integer, numeric, public.service_location, text, text, integer, text, text
) is 'بحث الممرضين المعتمدين: السعر الحالي والتقييم ونطاق مسافة تقريبي وأسباب مطابقة.';

grant execute on function public.search_providers(
  uuid, integer, numeric, public.service_location, text, text, integer, text, text
) to authenticated;

-- ===================== 37_request_matching.sql =====================
-- ============================================================================
-- 37 — المطابقة التلقائية: اقتراح ممرض لطلب خدمة مؤسسة
-- المؤسسة تفتح الطلب، والنظام يرتّب ممرضيها المناسبين له. الترتيب اقتراح فقط:
-- لا يُسند شيئًا من تلقاء نفسه، والإسناد يبقى قرار موظف المؤسسة.
-- كل الحساب على السيرفر: لا تُقبل من العميل إحداثيات ولا أوزان ولا ترتيب.
-- المسافة تظهر كنطاق تقريبي فقط، ولا يُرجع أي إحداثيات ولا أي رقم مسافة دقيق.
-- الاقتراح لا يخرج عن ممرضي المؤسسة النشطين المعتمدين المستعدين للحجز.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create or replace function public.suggest_nurses_for_request(
  p_request_id uuid,
  p_limit      integer default 10
)
returns table (
  provider_id      uuid,
  display_name     text,
  price_minor      integer,
  currency         text,
  rating           numeric,
  distance_band    text,
  is_verified      boolean,
  has_availability boolean,
  match_score      numeric,
  match_reasons    text[],
  area_governorate text,
  area_city        text
)
language sql
stable
security definer
set search_path = ''
as $$
  with req as (
    -- الطلب لا يُقرأ إلا لموظف المؤسسة صاحبة الطلب (أو المشرف العام).
    select r.id, r.institution_id, r.service_id, r.patient_profile_id, r.preferred_at
    from public.institution_service_requests r
    where r.id = p_request_id
      and (
        app_private.is_staff_of(r.institution_id)
        or app_private.is_super_admin()
      )
  ), origin as (
    -- أصل المسافة: عنوان المريض الافتراضي المحفوظ. لا يأتي من التطبيق.
    select pa.latitude, pa.longitude
    from public.patient_addresses pa
    where pa.patient_id = (select patient_profile_id from req)
      and pa.is_default
      and pa.latitude is not null
      and pa.longitude is not null
    limit 1
  ), base as (
    select
      p.id as provider_id,
      p.display_name,
      np.verification_status = 'verified' as is_verified,
      pr.amount_minor,
      pr.currency,
      coalesce(rv.rating, 0)::numeric as rating,
      case
        when o.latitude is not null and loc.latitude is not null
          then app_private.distance_km(o.latitude, o.longitude, loc.latitude, loc.longitude)
        else null
      end as distance_km,
      exists (
        select 1 from public.availability_rules ar
        where ar.provider_id = p.id and ar.is_active
      ) as has_availability,
      case
        when (select preferred_at from req) is null then false
        else exists (
          select 1 from public.bookings b
          where b.provider_id = p.id
            and b.status in ('confirmed', 'in_progress')
            and b.scheduled_start < (select preferred_at from req) + interval '1 hour'
            and b.scheduled_end > (select preferred_at from req)
        )
      end as has_conflict,
      area.governorate as area_governorate,
      area.city as area_city
    from public.providers p
    join public.institution_nurses inu on inu.provider_id = p.id
    left join public.nurse_profiles np on np.provider_id = p.id
    left join public.provider_locations loc on loc.provider_id = p.id
    left join public.nurse_service_areas area on area.provider_id = p.id
    left join origin o on true
    left join lateral (
      select pp.amount_minor, pp.currency
      from public.provider_pricing pp
      join public.provider_services ps on ps.id = pp.provider_service_id
      where ps.provider_id = p.id
        and ps.is_active
        and ps.approval_status = 'approved'
        and (
          (select service_id from req) is null
          or ps.service_id = (select service_id from req)
        )
        and pp.effective_to is null
      order by pp.amount_minor
      limit 1
    ) pr on true
    left join lateral (
      select avg(r.rating)::numeric as rating
      from public.reviews r
      join public.bookings b on b.id = r.booking_id
      where b.provider_id = p.id
    ) rv on true
    where inu.institution_id = (select institution_id from req)
      and inu.is_active
      and p.kind = 'nurse'
      and p.status = 'approved'
      and p.is_accepting_bookings
      and ((select service_id from req) is null or pr.amount_minor is not null)
  ), banded as (
    select
      base.*,
      case
        when base.distance_km is null then null
        when base.distance_km <= 2 then '0-2'
        when base.distance_km <= 5 then '2-5'
        when base.distance_km <= 10 then '5-10'
        else '10+'
      end as distance_band
    from base
  ), scored as (
    select
      banded.*,
      (
        (case when banded.is_verified then 2 else 0 end)
        + (case when banded.has_availability then 1 else 0 end)
        + coalesce(banded.rating, 0) / 5
        + (case when banded.distance_band in ('0-2', '2-5') then 0.5 else 0 end)
      )::numeric as score
    from banded
    -- من عنده حجز متعارض مع الوقت المطلوب لا يُقترح: الاقتراح يجب أن يكون قابلًا للحجز.
    where not banded.has_conflict
  )
  select
    scored.provider_id,
    scored.display_name,
    scored.amount_minor,
    scored.currency,
    scored.rating,
    scored.distance_band,
    scored.is_verified,
    scored.has_availability,
    scored.score as match_score,
    array_remove(array[
      case when scored.is_verified then 'verified' end,
      case when scored.has_availability then 'has_availability' end,
      case when scored.rating > 0 then 'rated' end,
      case when scored.distance_band in ('0-2', '2-5') then 'nearby' end,
      case when scored.amount_minor is not null then 'has_price' end,
      case when scored.area_city is not null then 'in_area' end
    ], null) as match_reasons,
    scored.area_governorate,
    scored.area_city
  from scored
  order by
    scored.score desc,
    scored.rating desc,
    scored.amount_minor asc nulls last,
    scored.display_name
  limit greatest(1, least(coalesce(p_limit, 10), 50));
$$;

comment on function public.suggest_nurses_for_request(uuid, integer) is
  'ترتيب ممرضي المؤسسة المناسبين لطلب خدمة: اعتماد وتوفر وتقييم ونطاق مسافة تقريبي. اقتراح فقط، والإسناد قرار الموظف.';

grant execute on function public.suggest_nurses_for_request(uuid, integer) to authenticated;

-- ===================== 38_booking_contact.sql =====================
-- ============================================================================
-- 38 — بيانات التواصل مع مقدّم الخدمة بعد قبول الحجز
-- رقم الممرض/مقدّم الخدمة لا يظهر للمريض إلا بعد قبول الحجز (confirmed) أو
-- أثناء الزيارة (in_progress). قبل القبول لا يُرجع شيء، وبعد الانتهاء كذلك.
-- لا يُرجع الرقم إلا لصاحب الحجز أو مقدّم الخدمة نفسه أو المشرف العام.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create or replace function public.booking_provider_contact(p_booking uuid)
returns table (
  provider_name  text,
  provider_phone text
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_patient  uuid;
  v_provider uuid;
  v_status   public.booking_status;
begin
  select b.patient_id, b.provider_id, b.status
    into v_patient, v_provider, v_status
  from public.bookings b
  where b.id = p_booking;

  if v_patient is null then
    return;
  end if;

  if auth.uid() <> v_patient
     and not app_private.owns_provider(v_provider)
     and not app_private.is_super_admin() then
    return;
  end if;

  -- قبل القبول لا رقم، وبعد انتهاء الحجز لا رقم.
  if v_status not in ('confirmed', 'in_progress') then
    return;
  end if;

  return query
  select p.display_name, pr.phone
  from public.providers p
  join public.profiles pr on pr.id = p.profile_id
  where p.id = v_provider;
end $$;

comment on function public.booking_provider_contact(uuid) is
  'رقم مقدّم الخدمة لصاحب الحجز بعد قبول الحجز فقط. قبل القبول وبعد الانتهاء لا شيء.';

grant execute on function public.booking_provider_contact(uuid) to authenticated, service_role;

-- ===================== 39_admin_console.sql =====================
-- ============================================================================
-- 39 — لوحة الأدمن: التوثيق، الحجوزات، المؤسسات، المدفوعات، الإحصائيات، الدعم
-- كل عمليات الأدمن تمر عبر دوال security definer تتحقق من super_admin أولًا،
-- وتُسجّل كل عملية إدارية في سجل تدقيق append-only (لا تعديل ولا حذف).
-- لا حذف لبيانات المستخدمين: التعليق والإغلاق فقط.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- أنواع الدعم
-- ---------------------------------------------------------------------------
do $$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'support_ticket_status' and n.nspname = 'public') then
    create type public.support_ticket_status as enum ('open', 'in_review', 'resolved', 'closed');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'support_ticket_category' and n.nspname = 'public') then
    create type public.support_ticket_category as enum (
      'booking', 'payment', 'verification', 'account', 'complaint', 'other'
    );
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- سجل تدقيق الأدمن: يُكتب من الدوال فقط، ويُقرأ للأدمن فقط.
-- ---------------------------------------------------------------------------
create table if not exists public.admin_audit_log (
  id                bigserial primary key,
  actor_profile_id  uuid references public.profiles (id) on delete set null,
  action            text not null check (char_length(action) between 1 and 80),
  target_table      text not null check (char_length(target_table) between 1 and 63),
  target_id         uuid,
  details           jsonb not null default '{}'::jsonb,
  created_at        timestamptz not null default now()
);

comment on table public.admin_audit_log is
  'سجل كل عملية إدارية: مَن، ماذا، على أي صف، ومتى. لا يُعدَّل ولا يُحذف.';

create index if not exists admin_audit_log_created_idx on public.admin_audit_log (created_at desc);
create index if not exists admin_audit_log_target_idx on public.admin_audit_log (target_table, target_id);

alter table public.admin_audit_log enable row level security;

drop policy if exists admin_audit_log_admin_read on public.admin_audit_log;
create policy admin_audit_log_admin_read on public.admin_audit_log
  for select to authenticated
  using (app_private.is_super_admin());

-- لا سياسة insert/update/delete: الكتابة من الدوال security definer فقط،
-- ولا يمكن تعديل السجل أو حذفه من أي عميل.

create or replace function app_private.log_admin_action(
  p_action text,
  p_target_table text,
  p_target_id uuid,
  p_details jsonb default '{}'::jsonb
)
returns void
language sql
security definer
set search_path = ''
as $$
  insert into public.admin_audit_log (actor_profile_id, action, target_table, target_id, details)
  values (auth.uid(), p_action, p_target_table, p_target_id, coalesce(p_details, '{}'::jsonb));
$$;

revoke all on function app_private.log_admin_action(text, text, uuid, jsonb) from public;

-- ---------------------------------------------------------------------------
-- الدعم: تذكرة + رسائل. رسالة داخلية لا يراها إلا الأدمن.
-- ---------------------------------------------------------------------------
create table if not exists public.support_tickets (
  id            uuid primary key default gen_random_uuid(),
  opened_by     uuid not null references public.profiles (id) on delete cascade,
  booking_id    uuid references public.bookings (id) on delete set null,
  category      public.support_ticket_category not null default 'other',
  subject       text not null check (char_length(subject) between 3 and 120),
  status        public.support_ticket_status not null default 'open',
  assigned_to   uuid references public.profiles (id) on delete set null,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

comment on table public.support_tickets is
  'تذاكر الدعم. الإغلاق لا يحذف التذكرة ولا رسائلها.';

create index if not exists support_tickets_opened_idx on public.support_tickets (opened_by, created_at desc);
create index if not exists support_tickets_status_idx on public.support_tickets (status, created_at desc);

create table if not exists public.support_ticket_messages (
  id                uuid primary key default gen_random_uuid(),
  ticket_id         uuid not null references public.support_tickets (id) on delete cascade,
  author_profile_id uuid not null references public.profiles (id) on delete cascade,
  body              text not null check (char_length(body) between 1 and 4000),
  is_internal       boolean not null default false,
  created_at        timestamptz not null default now()
);

comment on column public.support_ticket_messages.is_internal is
  'ملاحظة داخلية لفريق الدعم: لا تظهر لصاحب التذكرة.';

create index if not exists support_ticket_messages_ticket_idx
  on public.support_ticket_messages (ticket_id, created_at);

drop trigger if exists support_tickets_set_updated_at on public.support_tickets;
create trigger support_tickets_set_updated_at
  before update on public.support_tickets
  for each row execute function app_private.set_updated_at();

alter table public.support_tickets enable row level security;
alter table public.support_ticket_messages enable row level security;

drop policy if exists support_tickets_owner_read on public.support_tickets;
create policy support_tickets_owner_read on public.support_tickets
  for select to authenticated
  using (opened_by = auth.uid() or app_private.is_super_admin());

drop policy if exists support_tickets_owner_insert on public.support_tickets;
create policy support_tickets_owner_insert on public.support_tickets
  for insert to authenticated
  with check (opened_by = auth.uid() and status = 'open' and assigned_to is null);

drop policy if exists support_tickets_owner_close on public.support_tickets;
create policy support_tickets_owner_close on public.support_tickets
  for update to authenticated
  using (opened_by = auth.uid() or app_private.is_super_admin())
  with check (opened_by = auth.uid() or app_private.is_super_admin());

drop policy if exists support_messages_read on public.support_ticket_messages;
create policy support_messages_read on public.support_ticket_messages
  for select to authenticated
  using (
    app_private.is_super_admin()
    or (
      not is_internal
      and exists (
        select 1 from public.support_tickets t
        where t.id = ticket_id and t.opened_by = auth.uid()
      )
    )
  );

drop policy if exists support_messages_insert on public.support_ticket_messages;
create policy support_messages_insert on public.support_ticket_messages
  for insert to authenticated
  with check (
    author_profile_id = auth.uid()
    and (
      app_private.is_super_admin()
      or (
        not is_internal
        and exists (
          select 1 from public.support_tickets t
          where t.id = ticket_id and t.opened_by = auth.uid()
        )
      )
    )
  );

-- ---------------------------------------------------------------------------
-- عمليات الأدمن (كلها تتحقق من super_admin وتُسجّل في التدقيق)
-- ---------------------------------------------------------------------------
create or replace function app_private.require_super_admin()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not app_private.is_super_admin() then
    raise exception 'not authorized' using errcode = '42501';
  end if;
end $$;

revoke all on function app_private.require_super_admin() from public;

-- مراجعة مستند توثيق (قبول/رفض) — لا حذف للمستند.
create or replace function public.admin_review_document(
  p_document_id uuid,
  p_decision public.document_status,
  p_note text default null
)
returns public.documents
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_doc public.documents;
begin
  perform app_private.require_super_admin();

  if p_decision not in ('verified', 'rejected') then
    raise exception 'invalid decision' using errcode = '22023';
  end if;

  if p_decision = 'rejected' and (p_note is null or char_length(btrim(p_note)) < 3) then
    raise exception 'rejection requires a note' using errcode = '22023';
  end if;

  update public.documents d
     set status = p_decision,
         reviewed_by = auth.uid(),
         reviewed_at = now(),
         review_note = p_note
   where d.id = p_document_id
   returning * into v_doc;

  if v_doc.id is null then
    raise exception 'document not found' using errcode = 'P0002';
  end if;

  perform app_private.log_admin_action(
    'document.' || p_decision::text,
    'documents',
    v_doc.id,
    jsonb_build_object('owner_profile_id', v_doc.owner_profile_id, 'note', p_note)
  );

  return v_doc;
end $$;

revoke all on function public.admin_review_document(uuid, public.document_status, text) from public;
grant execute on function public.admin_review_document(uuid, public.document_status, text) to authenticated;

-- تغيير حالة مقدّم خدمة (اعتماد/تعليق) مع سبب إلزامي للتعليق.
create or replace function public.admin_set_provider_status(
  p_provider_id uuid,
  p_status public.provider_status,
  p_reason text default null
)
returns public.providers
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_provider public.providers;
begin
  perform app_private.require_super_admin();

  if p_status = 'suspended' and (p_reason is null or char_length(btrim(p_reason)) < 3) then
    raise exception 'suspension requires a reason' using errcode = '22023';
  end if;

  update public.providers p
     set status = p_status
   where p.id = p_provider_id
   returning * into v_provider;

  if v_provider.id is null then
    raise exception 'provider not found' using errcode = 'P0002';
  end if;

  perform app_private.log_admin_action(
    'provider.' || p_status::text,
    'providers',
    v_provider.id,
    jsonb_build_object('reason', p_reason)
  );

  return v_provider;
end $$;

revoke all on function public.admin_set_provider_status(uuid, public.provider_status, text) from public;
grant execute on function public.admin_set_provider_status(uuid, public.provider_status, text) to authenticated;

-- اعتماد مؤسسة أو تعليقها.
create or replace function public.admin_set_institution_status(
  p_institution_id uuid,
  p_status public.institution_status,
  p_reason text default null
)
returns public.institutions
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_inst public.institutions;
begin
  perform app_private.require_super_admin();

  if p_status in ('suspended', 'closed')
     and (p_reason is null or char_length(btrim(p_reason)) < 3) then
    raise exception 'suspension requires a reason' using errcode = '22023';
  end if;

  update public.institutions i
     set status = p_status
   where i.id = p_institution_id
   returning * into v_inst;

  if v_inst.id is null then
    raise exception 'institution not found' using errcode = 'P0002';
  end if;

  perform app_private.log_admin_action(
    'institution.' || p_status::text,
    'institutions',
    v_inst.id,
    jsonb_build_object('reason', p_reason)
  );

  return v_inst;
end $$;

revoke all on function public.admin_set_institution_status(uuid, public.institution_status, text) from public;
grant execute on function public.admin_set_institution_status(uuid, public.institution_status, text) to authenticated;

-- إسناد تذكرة دعم وتغيير حالتها.
create or replace function public.admin_update_ticket(
  p_ticket_id uuid,
  p_status public.support_ticket_status default null,
  p_assignee uuid default null
)
returns public.support_tickets
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ticket public.support_tickets;
begin
  perform app_private.require_super_admin();

  update public.support_tickets t
     set status = coalesce(p_status, t.status),
         assigned_to = coalesce(p_assignee, t.assigned_to)
   where t.id = p_ticket_id
   returning * into v_ticket;

  if v_ticket.id is null then
    raise exception 'ticket not found' using errcode = 'P0002';
  end if;

  perform app_private.log_admin_action(
    'ticket.updated',
    'support_tickets',
    v_ticket.id,
    jsonb_build_object('status', v_ticket.status, 'assigned_to', v_ticket.assigned_to)
  );

  return v_ticket;
end $$;

revoke all on function public.admin_update_ticket(uuid, public.support_ticket_status, uuid) from public;
grant execute on function public.admin_update_ticket(uuid, public.support_ticket_status, uuid) to authenticated;

-- ---------------------------------------------------------------------------
-- إحصائيات المنصة (قراءة للأدمن فقط، بلا أي بيانات طبية)
-- ---------------------------------------------------------------------------
create or replace view public.admin_platform_stats
with (security_invoker = true)
as
select
  (select count(*) from public.providers)                                   as providers_total,
  (select count(*) from public.providers where status = 'approved')         as providers_approved,
  (select count(*) from public.providers where status = 'pending_review')   as providers_pending,
  (select count(*) from public.providers where status = 'suspended')        as providers_suspended,
  (select count(*) from public.institutions)                                as institutions_total,
  (select count(*) from public.institutions where status = 'pending')       as institutions_pending,
  (select count(*) from public.documents where status = 'pending')          as documents_pending,
  (select count(*) from public.bookings)                                    as bookings_total,
  (select count(*) from public.bookings where status = 'completed')         as bookings_completed,
  (select count(*) from public.bookings where status in ('cancelled', 'declined', 'no_show')) as bookings_ended_early,
  (select coalesce(sum(total_minor), 0) from public.booking_financials)     as gmv_minor,
  (select coalesce(sum(commission_amount_minor + platform_fee_minor), 0)
     from public.booking_financials)                                        as platform_revenue_minor,
  (select count(*) from public.support_tickets where status in ('open', 'in_review')) as tickets_open;

comment on view public.admin_platform_stats is
  'أرقام لوحة الأدمن. security_invoker = true حتى تُطبَّق RLS الجداول على القارئ.';

grant select on public.admin_platform_stats to authenticated;

-- أداء الحجوزات اليومي لآخر 30 يومًا (للرسم البياني).
create or replace view public.admin_daily_bookings
with (security_invoker = true)
as
select
  date_trunc('day', b.created_at)::date as day,
  count(*)                              as bookings,
  count(*) filter (where b.status = 'completed') as completed,
  coalesce(sum(f.total_minor), 0)        as gmv_minor,
  coalesce(sum(f.commission_amount_minor + f.platform_fee_minor), 0) as revenue_minor
from public.bookings b
left join public.booking_financials f on f.booking_id = b.id
where b.created_at >= now() - interval '30 days'
group by 1
order by 1;

comment on view public.admin_daily_bookings is
  'حجوزات وإيراد كل يوم لآخر ٣٠ يومًا.';

grant select on public.admin_daily_bookings to authenticated;

-- ---------------------------------------------------------------------------
-- الصلاحيات: القراءة والكتابة تُمنح للدور authenticated، وRLS يحدد الصفوف.
-- سجل التدقيق: قراءة للأدمن فقط (السياسة)، ولا كتابة مباشرة أبدًا.
-- ---------------------------------------------------------------------------
grant select on public.admin_audit_log to authenticated;
grant select, insert, update on public.support_tickets to authenticated;
grant select, insert on public.support_ticket_messages to authenticated;

commit;
