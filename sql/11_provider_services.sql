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
