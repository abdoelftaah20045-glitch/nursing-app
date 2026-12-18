-- ============================================================================
-- 31 — موافقة المريض على مشاركة بياناته الطبية
-- البيانات الطبية (الحساسة) لا تُقرأ من الممرض المعالج إلا بموافقة صريحة.
-- بلا موافقة: صاحبها والمشرف العام فقط.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

alter table public.patient_profiles
  add column if not exists medical_share_consent boolean not null default false;

alter table public.patient_profiles
  add column if not exists consent_updated_at timestamptz;

comment on column public.patient_profiles.medical_share_consent is
  'موافقة صريحة على إظهار الحقول الطبية للممرض المعالج في حجز قائم.';

create or replace function app_private.can_read_patient_medical(p_patient uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    p_patient = auth.uid()
    or app_private.is_super_admin()
    or (
      coalesce((
        select pp.medical_share_consent
        from public.patient_profiles pp
        where pp.profile_id = p_patient
      ), false)
      and app_private.is_treating_patient(p_patient)
    )
$$;

-- الموافقة تُسجَّل بوقتها كلما تغيّرت.
create or replace function app_private.track_medical_consent()
returns trigger
language plpgsql
as $$
begin
  if new.medical_share_consent is distinct from old.medical_share_consent then
    new.consent_updated_at := now();
  end if;
  return new;
end;
$$;

drop trigger if exists patient_profiles_consent on public.patient_profiles;
create trigger patient_profiles_consent
  before update on public.patient_profiles
  for each row execute function app_private.track_medical_consent();

grant execute on function app_private.can_read_patient_medical(uuid) to authenticated, service_role;
