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

-- هل المستخدم الحالي طرف معالج في حجز قائم مع هذا المريض؟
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
      and b.status in ('requested', 'confirmed', 'in_progress')
      and (
        app_private.can_manage_provider(b.provider_id)
        or (b.institution_id is not null and app_private.is_staff_of(b.institution_id))
      )
  )
$$;

create or replace function app_private.can_read_patient_medical(p_patient uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select p_patient = auth.uid()
    or app_private.is_super_admin()
    or app_private.is_treating_patient(p_patient)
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
