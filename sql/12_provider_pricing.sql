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
