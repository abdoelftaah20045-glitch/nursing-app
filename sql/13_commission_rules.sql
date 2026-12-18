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
