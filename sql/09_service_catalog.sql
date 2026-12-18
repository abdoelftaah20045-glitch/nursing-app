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
