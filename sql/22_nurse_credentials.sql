-- ============================================================================
-- 14 — مؤهلات الممرض وتراخيصه
-- الترخيص ورقمه وجهة إصداره لا يظهران للمرضى؛ يظهر منهما فقط أن الممرض
-- «موثّق». الوصول هنا لصاحب الملف، وموظفي مؤسسته، والمشرف العام.
-- document_id يُربط لاحقًا بجدول المستندات (المفتاح الأجنبي يُضاف في الملف 23).
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.nurse_credentials (
  id                  uuid primary key default gen_random_uuid(),
  provider_id         uuid not null references public.providers (id) on delete cascade,
  kind                public.qualification_kind not null,
  title               text not null check (char_length(btrim(title)) between 2 and 200),
  issuer              text check (issuer is null or char_length(issuer) <= 200),
  reference_number    text check (reference_number is null or char_length(reference_number) <= 80),
  issued_on           date,
  expires_on          date,
  document_id         uuid,
  verification_status public.verification_status not null default 'unverified',
  verified_at         timestamptz,
  verified_by         uuid references public.profiles (id) on delete set null,
  notes               text check (notes is null or char_length(notes) <= 500),
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  constraint nurse_credentials_dates check (expires_on is null or issued_on is null or expires_on > issued_on)
);

comment on table public.nurse_credentials is
  'تراخيص ومؤهلات الممرض. لا تُعرض للمرضى؛ يكفي شارة «موثّق» في بروفايله.';

create index if not exists nurse_credentials_provider_idx on public.nurse_credentials (provider_id);
create unique index if not exists nurse_credentials_reference_key
  on public.nurse_credentials (kind, lower(reference_number)) where reference_number is not null;

drop trigger if exists nurse_credentials_set_updated_at on public.nurse_credentials;
create trigger nurse_credentials_set_updated_at
  before update on public.nurse_credentials
  for each row execute function app_private.set_updated_at();

create or replace function app_private.guard_nurse_credential()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' then
    if new.provider_id <> old.provider_id then
      raise exception 'لا يمكن نقل المؤهل إلى ممرض آخر' using errcode = '42501';
    end if;
    if new.verification_status <> old.verification_status
       and not app_private.is_super_admin()
       and not app_private.can_review_provider_service(old.provider_id) then
      raise exception 'التحقق من المؤهل يحتاج صلاحية' using errcode = '42501';
    end if;
    if new.verification_status <> old.verification_status then
      new.verified_at := now();
      new.verified_by := auth.uid();
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists nurse_credentials_guard on public.nurse_credentials;
create trigger nurse_credentials_guard
  before insert or update on public.nurse_credentials
  for each row execute function app_private.guard_nurse_credential();

alter table public.nurse_credentials enable row level security;

drop policy if exists nurse_credentials_select on public.nurse_credentials;
create policy nurse_credentials_select on public.nurse_credentials
  for select to authenticated
  using (app_private.can_manage_provider(provider_id) or app_private.can_review_provider_service(provider_id));

drop policy if exists nurse_credentials_insert on public.nurse_credentials;
create policy nurse_credentials_insert on public.nurse_credentials
  for insert to authenticated
  with check (app_private.can_manage_provider(provider_id));

drop policy if exists nurse_credentials_update on public.nurse_credentials;
create policy nurse_credentials_update on public.nurse_credentials
  for update to authenticated
  using (app_private.can_manage_provider(provider_id) or app_private.can_review_provider_service(provider_id))
  with check (app_private.can_manage_provider(provider_id) or app_private.can_review_provider_service(provider_id));

drop policy if exists nurse_credentials_delete on public.nurse_credentials;
create policy nurse_credentials_delete on public.nurse_credentials
  for delete to authenticated
  using (app_private.can_manage_provider(provider_id) and verification_status <> 'verified');
