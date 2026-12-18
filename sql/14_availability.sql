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
