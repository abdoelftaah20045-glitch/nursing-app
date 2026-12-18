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
