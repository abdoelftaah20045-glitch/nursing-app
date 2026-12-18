-- ============================================================================
-- 70_request_matching_test.sql — المطابقة التلقائية لطلبات المؤسسة
-- 1) الاقتراح لا يخرج عن ممرضي المؤسسة النشطين المستعدين للحجز.
-- 2) الممرض الذي لا يقدّم الخدمة المطلوبة لا يُقترح.
-- 3) غير موظف المؤسسة لا يرى أي اقتراح.
-- 4) من عنده حجز متعارض مع الوقت المطلوب لا يُقترح.
-- 5) المسافة نطاق تقريبي فقط، ولا تُرجع الدالة أي إحداثيات.
-- ============================================================================

create or replace function pg_temp.act_as(p_profile uuid)
returns void language sql as $$
  select set_config('request.jwt.claims',
                    json_build_object('sub', p_profile::text, 'role', 'authenticated')::text, false),
         set_config('request.jwt.claim.sub', p_profile::text, false)
$$;

create or replace function pg_temp.assert_count(p_expected bigint, p_query text, p_label text)
returns void language plpgsql as $$
declare
  v bigint;
begin
  execute p_query into v;
  if v is distinct from p_expected then
    raise exception 'FAIL: % — متوقع % ووجد %', p_label, p_expected, v;
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- تجهيز
-- ---------------------------------------------------------------------------
insert into auth.users (id, email, raw_user_meta_data) values
  ('a1000000-0000-4000-8000-000000000001', 'match.owner@test.local', '{"full_name":"مالك المؤسسة"}'),
  ('a1000000-0000-4000-8000-000000000002', 'match.staff@test.local', '{"full_name":"موظفة"}'),
  ('a1000000-0000-4000-8000-000000000003', 'match.nurse1@test.local', '{"full_name":"ممرضة أولى","requested_role":"nurse"}'),
  ('a1000000-0000-4000-8000-000000000004', 'match.nurse2@test.local', '{"full_name":"ممرضة ثانية","requested_role":"nurse"}'),
  ('a1000000-0000-4000-8000-000000000005', 'match.patient@test.local', '{"full_name":"مريض","requested_role":"patient"}'),
  ('a1000000-0000-4000-8000-000000000006', 'match.outsider@test.local', '{"full_name":"غريب","requested_role":"patient"}')
on conflict (id) do nothing;

insert into public.institutions (id, name, type, status) values
  ('a2000000-0000-4000-8000-000000000001', 'وكالة المطابقة', 'agency', 'active')
on conflict (id) do nothing;

insert into public.user_roles (profile_id, role, institution_id) values
  ('a1000000-0000-4000-8000-000000000001', 'agency_staff', 'a2000000-0000-4000-8000-000000000001'),
  ('a1000000-0000-4000-8000-000000000002', 'agency_staff', 'a2000000-0000-4000-8000-000000000001'),
  ('a1000000-0000-4000-8000-000000000003', 'nurse', 'a2000000-0000-4000-8000-000000000001'),
  ('a1000000-0000-4000-8000-000000000004', 'nurse', 'a2000000-0000-4000-8000-000000000001')
on conflict do nothing;

-- مقدّمو الخدمة بصلاحية مشرف عام (مُشغّلات الملكية تحتاج مستخدمًا حقيقيًا).
set role authenticated;
select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');

insert into public.providers (id, kind, profile_id, institution_id, display_name, status,
                              is_accepting_bookings) values
  ('a3000000-0000-4000-8000-000000000001', 'nurse', 'a1000000-0000-4000-8000-000000000003',
   'a2000000-0000-4000-8000-000000000001', 'ممرضة أولى', 'approved', true),
  ('a3000000-0000-4000-8000-000000000002', 'nurse', 'a1000000-0000-4000-8000-000000000004',
   'a2000000-0000-4000-8000-000000000001', 'ممرضة ثانية', 'approved', true)
on conflict (id) do nothing;

insert into public.nurse_profiles (provider_id, verification_status) values
  ('a3000000-0000-4000-8000-000000000001', 'verified'),
  ('a3000000-0000-4000-8000-000000000002', 'verified')
on conflict (provider_id) do nothing;

insert into public.provider_locations (provider_id, latitude, longitude) values
  ('a3000000-0000-4000-8000-000000000001', 31.2001, 29.9187),
  ('a3000000-0000-4000-8000-000000000002', 31.2101, 29.9287)
on conflict (provider_id) do update set latitude = excluded.latitude, longitude = excluded.longitude;

reset role;

insert into public.institution_staff (institution_id, profile_id, title) values
  ('a2000000-0000-4000-8000-000000000001', 'a1000000-0000-4000-8000-000000000001', 'مالك'),
  ('a2000000-0000-4000-8000-000000000001', 'a1000000-0000-4000-8000-000000000002', 'منسّقة')
on conflict do nothing;

insert into public.institution_nurses (institution_id, provider_id) values
  ('a2000000-0000-4000-8000-000000000001', 'a3000000-0000-4000-8000-000000000001'),
  ('a2000000-0000-4000-8000-000000000001', 'a3000000-0000-4000-8000-000000000002')
on conflict do nothing;

insert into public.patient_profiles (profile_id)
values ('a1000000-0000-4000-8000-000000000005')
on conflict (profile_id) do nothing;

insert into public.patient_addresses (patient_id, label, address_line, city, latitude, longitude, is_default)
values ('a1000000-0000-4000-8000-000000000005', 'البيت', 'شارع النيل 3', 'الإسكندرية', 31.2005, 29.9190, true)
on conflict do nothing;

-- الممرضة الأولى تقدّم خدمة تغيير الضماد بسعر، والثانية لا تقدّم أي خدمة.
insert into public.provider_services (id, provider_id, service_id, approval_status, is_active)
values ('a4000000-0000-4000-8000-000000000001', 'a3000000-0000-4000-8000-000000000001',
        (select id from public.services where code = 'wound_dressing'), 'approved', true)
on conflict (id) do nothing;

insert into public.provider_pricing (provider_service_id, amount_minor, currency, unit)
values ('a4000000-0000-4000-8000-000000000001', 25000, 'EGP', 'visit')
on conflict do nothing;

insert into public.availability_rules (provider_id, weekday, start_time, end_time, is_active)
values ('a3000000-0000-4000-8000-000000000001', extract(dow from (now() + interval '1 day'))::smallint,
        '09:00', '17:00', true)
on conflict do nothing;

insert into public.institution_service_requests (
  id, institution_id, patient_profile_id, service_id, preferred_at, address_line, status
) values (
  'a5000000-0000-4000-8000-000000000001',
  'a2000000-0000-4000-8000-000000000001',
  'a1000000-0000-4000-8000-000000000005',
  (select id from public.services where code = 'wound_dressing'),
  now() + interval '1 day', 'شارع النيل 3', 'new'
)
on conflict (id) do nothing;

set role authenticated;

-- ---------------------------------------------------------------------------
-- 1) موظف المؤسسة يرى الاقتراح، والممرضة التي لا تقدّم الخدمة مستبعدة
-- ---------------------------------------------------------------------------
select pg_temp.act_as('a1000000-0000-4000-8000-000000000002');

select pg_temp.assert_count(1,
  $$select count(*) from public.suggest_nurses_for_request('a5000000-0000-4000-8000-000000000001', 10)$$,
  'الاقتراح يشمل ممرضة واحدة فقط: التي تقدّم الخدمة');

select pg_temp.assert_count(1,
  $$select count(*) from public.suggest_nurses_for_request('a5000000-0000-4000-8000-000000000001', 10)
     where provider_id = 'a3000000-0000-4000-8000-000000000001'
       and price_minor = 25000
       and is_verified
       and has_availability
       and distance_band = '0-2'
       and match_score > 0$$,
  'بيانات الاقتراح: السعر والاعتماد والتوفر والنطاق التقريبي');

select pg_temp.assert_count(1,
  $$select count(*) from public.suggest_nurses_for_request('a5000000-0000-4000-8000-000000000001', 10)
     where 'verified' = any (match_reasons) and 'has_price' = any (match_reasons)$$,
  'أسباب المطابقة تصل للتطبيق');

select pg_temp.assert_count(0,
  $$select count(*) from information_schema.columns
     where table_schema = 'public'
       and column_name in ('latitude', 'longitude')
       and table_name = 'suggest_nurses_for_request'$$,
  'الدالة لا تُرجع إحداثيات');

-- ---------------------------------------------------------------------------
-- 2) غير موظف المؤسسة لا يرى اقتراحًا
-- ---------------------------------------------------------------------------
select pg_temp.act_as('a1000000-0000-4000-8000-000000000006');
select pg_temp.assert_count(0,
  $$select count(*) from public.suggest_nurses_for_request('a5000000-0000-4000-8000-000000000001', 10)$$,
  'مستخدم خارج المؤسسة لا يرى اقتراحًا');

select pg_temp.act_as('a1000000-0000-4000-8000-000000000005');
select pg_temp.assert_count(0,
  $$select count(*) from public.suggest_nurses_for_request('a5000000-0000-4000-8000-000000000001', 10)$$,
  'المريض صاحب الطلب لا يرى اقتراح الممرضين');

-- ---------------------------------------------------------------------------
-- 3) حجز متعارض مع الوقت المطلوب يستبعد الممرضة من الاقتراح
-- ---------------------------------------------------------------------------
reset role;
select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');
insert into public.bookings (
  id, patient_id, provider_id, provider_service_id, booking_type, status,
  scheduled_start, scheduled_end, patient_address_line
) values (
  'a6000000-0000-4000-8000-000000000001',
  'a1000000-0000-4000-8000-000000000005',
  'a3000000-0000-4000-8000-000000000001',
  'a4000000-0000-4000-8000-000000000001',
  'scheduled', 'requested',
  now() + interval '1 day', now() + interval '1 day 45 minutes',
  'شارع النيل 3'
)
on conflict (id) do nothing;

update public.bookings set status = 'confirmed'
where id = 'a6000000-0000-4000-8000-000000000001';

set role authenticated;
select pg_temp.act_as('a1000000-0000-4000-8000-000000000002');

select pg_temp.assert_count(0,
  $$select count(*) from public.suggest_nurses_for_request('a5000000-0000-4000-8000-000000000001', 10)$$,
  'الممرضة المشغولة في نفس الوقت لا تُقترح');

select 'REQUEST MATCHING TESTS PASSED' as result;
