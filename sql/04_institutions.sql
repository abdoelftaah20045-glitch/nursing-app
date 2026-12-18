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
