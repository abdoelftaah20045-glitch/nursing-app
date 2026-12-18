-- ============================================================================
-- 38 — بيانات التواصل مع مقدّم الخدمة بعد قبول الحجز
-- رقم الممرض/مقدّم الخدمة لا يظهر للمريض إلا بعد قبول الحجز (confirmed) أو
-- أثناء الزيارة (in_progress). قبل القبول لا يُرجع شيء، وبعد الانتهاء كذلك.
-- لا يُرجع الرقم إلا لصاحب الحجز أو مقدّم الخدمة نفسه أو المشرف العام.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create or replace function public.booking_provider_contact(p_booking uuid)
returns table (
  provider_name  text,
  provider_phone text
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_patient  uuid;
  v_provider uuid;
  v_status   public.booking_status;
begin
  select b.patient_id, b.provider_id, b.status
    into v_patient, v_provider, v_status
  from public.bookings b
  where b.id = p_booking;

  if v_patient is null then
    return;
  end if;

  if auth.uid() <> v_patient
     and not app_private.owns_provider(v_provider)
     and not app_private.is_super_admin() then
    return;
  end if;

  -- قبل القبول لا رقم، وبعد انتهاء الحجز لا رقم.
  if v_status not in ('confirmed', 'in_progress') then
    return;
  end if;

  return query
  select p.display_name, pr.phone
  from public.providers p
  join public.profiles pr on pr.id = p.profile_id
  where p.id = v_provider;
end $$;

comment on function public.booking_provider_contact(uuid) is
  'رقم مقدّم الخدمة لصاحب الحجز بعد قبول الحجز فقط. قبل القبول وبعد الانتهاء لا شيء.';

grant execute on function public.booking_provider_contact(uuid) to authenticated, service_role;
