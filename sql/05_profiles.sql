-- ============================================================================
-- 05 — الملفات الشخصية
-- صف واحد لكل مستخدم في Supabase Auth (نفس المعرّف id).
-- رقم الهاتف هنا حقل بيانات شخصية فقط، وليس وسيلة تسجيل دخول.
-- إنشاء الصف تلقائيًا عند تسجيل مستخدم جديد في auth.users.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.profiles (
  id           uuid primary key references auth.users (id) on delete cascade,
  full_name    text not null default '' check (char_length(full_name) <= 120),
  phone        text check (phone is null or phone ~ '^\+[1-9][0-9]{7,14}$'),
  locale       public.locale_code not null default 'ar',
  is_active    boolean not null default true,
  last_seen_at timestamptz,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

comment on table public.profiles is
  'بيانات المستخدم الأساسية. الدور ليس هنا بل في user_roles، وقد يكون للمستخدم أكثر من دور.';

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function app_private.set_updated_at();

-- إنشاء الملف الشخصي والدور الأول تلقائيًا عند تسجيل مستخدم جديد.
-- التطبيق يرسل في بيانات التسجيل: full_name و phone و requested_role.
-- الدور المسموح هنا: patient أو nurse فقط. أي قيمة أخرى تصبح patient.
-- أدوار الطاقم والمشرف العام تُمنح من قاعدة البيانات، لا من التطبيق.
create or replace function app_private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_requested text := coalesce(new.raw_user_meta_data ->> 'requested_role', 'patient');
begin
  insert into public.profiles (id, full_name, phone)
  values (
    new.id,
    coalesce(nullif(btrim(new.raw_user_meta_data ->> 'full_name'), ''), ''),
    nullif(btrim(new.raw_user_meta_data ->> 'phone'), '')
  )
  on conflict (id) do nothing;

  if v_requested not in ('patient', 'nurse') then
    v_requested := 'patient';
  end if;

  insert into public.user_roles (profile_id, role)
  values (new.id, v_requested::public.user_role)
  on conflict do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function app_private.handle_new_user();
