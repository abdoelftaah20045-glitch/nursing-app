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
