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
