-- ============================================================================
-- 13 — تفاصيل الممرض
-- صف واحد لكل مقدّم خدمة من نوع nurse. يحتوي ما يراه المريض في البروفايل:
-- الخبرة، اللغات، نطاق التغطية، نوع الزيارة، وصورة شخصية في مخزن خاص.
-- بيانات الترخيص الحساسة ليست هنا، بل في nurse_credentials (الملف 14).
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.nurse_profiles (
  provider_id        uuid primary key references public.providers (id) on delete cascade,
  years_experience   integer not null default 0 check (years_experience between 0 and 60),
  about              text check (about is null or char_length(about) <= 2000),
  languages          text[] not null default array['ar']::text[],
  home_visits        boolean not null default true,
  center_visits      boolean not null default false,
  service_radius_km  integer check (service_radius_km is null or service_radius_km between 1 and 200),
  max_daily_bookings integer check (max_daily_bookings is null or max_daily_bookings between 1 and 20),
  avatar_path        text check (avatar_path is null or avatar_path ~ '^[0-9a-f-]{36}/[A-Za-z0-9._-]{1,120}$'),
  verification_status public.verification_status not null default 'unverified',
  verified_at        timestamptz,
  verified_by        uuid references public.profiles (id) on delete set null,
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now()
);

comment on table public.nurse_profiles is
  'الملف المهني العلني للممرض. صورة الشخصية مسار داخل bucket خاص (avatars).';

create index if not exists nurse_profiles_verification_idx on public.nurse_profiles (verification_status);

drop trigger if exists nurse_profiles_set_updated_at on public.nurse_profiles;
create trigger nurse_profiles_set_updated_at
  before update on public.nurse_profiles
  for each row execute function app_private.set_updated_at();

-- الملف المهني للممرض فقط
create or replace function app_private.validate_nurse_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_kind public.provider_kind;
begin
  select p.kind into v_kind from public.providers p where p.id = new.provider_id;
  if v_kind is distinct from 'nurse' then
    raise exception 'الملف المهني للممرضين فقط' using errcode = '23514';
  end if;

  if new.avatar_path is not null
     and split_part(new.avatar_path, '/', 1) <> (
       select p.profile_id::text from public.providers p where p.id = new.provider_id
     ) then
    raise exception 'مسار الصورة يجب أن يبدأ بمعرّف صاحبها' using errcode = '23514';
  end if;

  if tg_op = 'UPDATE' and new.verification_status <> old.verification_status
     and not app_private.is_super_admin()
     and not (old.verification_status = 'unverified' and new.verification_status = 'pending') then
    raise exception 'التحقق من الممرض يحتاج صلاحية' using errcode = '42501';
  end if;

  if new.verification_status = 'verified' and tg_op = 'UPDATE'
     and new.verification_status <> old.verification_status then
    new.verified_at := now();
    new.verified_by := auth.uid();
  end if;

  return new;
end;
$$;

drop trigger if exists nurse_profiles_validate on public.nurse_profiles;
create trigger nurse_profiles_validate
  before insert or update on public.nurse_profiles
  for each row execute function app_private.validate_nurse_profile();

alter table public.nurse_profiles enable row level security;

-- بروفايل الممرض المعتمد يظهر للمرضى (اسم، خبرة، تقييم، سعر) — وهذا مقصود.
drop policy if exists nurse_profiles_select on public.nurse_profiles;
create policy nurse_profiles_select on public.nurse_profiles
  for select to authenticated
  using (app_private.can_manage_provider(provider_id) or app_private.provider_is_visible(provider_id));

drop policy if exists nurse_profiles_insert on public.nurse_profiles;
create policy nurse_profiles_insert on public.nurse_profiles
  for insert to authenticated
  with check (app_private.can_manage_provider(provider_id));

drop policy if exists nurse_profiles_update on public.nurse_profiles;
create policy nurse_profiles_update on public.nurse_profiles
  for update to authenticated
  using (app_private.can_manage_provider(provider_id))
  with check (app_private.can_manage_provider(provider_id));
