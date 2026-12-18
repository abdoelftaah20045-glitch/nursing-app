-- ============================================================================
-- 60_security_hardening_test.sql — حدود الخصوصية بعد المراجعة الأمنية
-- 1) نقاط التتبع: الطاقم المعيَّن على الحجز فقط، وأثناء حجز نشط، وبمشاركة مفعّلة.
-- 2) الملف الطبي: حقول دنيا فقط، بموافقة صريحة، وللمعيَّن على حجز نشط.
-- 3) الاحتفاظ: النقاط تُحذف بانتهاء الحجز، والبقايا بعد 24 ساعة.
-- 4) المسافة: نطاق تقريبي محسوب على السيرفر بلا إحداثيات من العميل.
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

create or replace function pg_temp.expect_error(p_sql text, p_label text)
returns void language plpgsql as $$
begin
  begin
    execute p_sql;
  exception when others then
    return;
  end;
  raise exception 'FAIL: % — العملية كان يجب أن تُرفض', p_label;
end $$;

-- ---------------------------------------------------------------------------
-- تجهيز: مؤسسة، موظفة معيَّنة، موظف غير معيَّن، ممرضة، مريضتان، حجز
-- ---------------------------------------------------------------------------
insert into auth.users (id, email, raw_user_meta_data) values
  ('f0000000-0000-4000-8000-000000000001', 'sec.owner@test.local', '{"full_name":"مالك"}'),
  ('f0000000-0000-4000-8000-000000000002', 'sec.assigned@test.local', '{"full_name":"موظفة معيَّنة"}'),
  ('f0000000-0000-4000-8000-000000000003', 'sec.other@test.local', '{"full_name":"موظف غير معيَّن"}'),
  ('f0000000-0000-4000-8000-000000000004', 'sec.nurse@test.local', '{"full_name":"ممرضة","requested_role":"nurse"}'),
  ('f0000000-0000-4000-8000-000000000005', 'sec.patient@test.local', '{"full_name":"مريضة","requested_role":"patient"}'),
  ('f0000000-0000-4000-8000-000000000006', 'sec.patient2@test.local', '{"full_name":"مريضة أخرى","requested_role":"patient"}')
on conflict (id) do nothing;

insert into public.institutions (id, name, type, status) values
  ('f1000000-0000-4000-8000-000000000001', 'وكالة الأمان', 'agency', 'active')
on conflict (id) do nothing;

insert into public.user_roles (profile_id, role, institution_id) values
  ('f0000000-0000-4000-8000-000000000001', 'agency_staff', 'f1000000-0000-4000-8000-000000000001'),
  ('f0000000-0000-4000-8000-000000000002', 'agency_staff', 'f1000000-0000-4000-8000-000000000001'),
  ('f0000000-0000-4000-8000-000000000003', 'agency_staff', 'f1000000-0000-4000-8000-000000000001'),
  ('f0000000-0000-4000-8000-000000000004', 'nurse', 'f1000000-0000-4000-8000-000000000001')
on conflict do nothing;

-- بقية التجهيز بصلاحية المشرف العام (مُشغّلات الملكية تحتاج مستخدمًا حقيقيًا).
set role authenticated;
select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');

insert into public.providers (id, kind, profile_id, institution_id, display_name, status,
                              is_accepting_bookings, share_tracking) values
  ('f2000000-0000-4000-8000-000000000001', 'nurse', 'f0000000-0000-4000-8000-000000000004',
   'f1000000-0000-4000-8000-000000000001', 'ممرضة الأمان', 'approved', true, true)
on conflict (id) do nothing;

insert into public.nurse_profiles (provider_id, verification_status)
values ('f2000000-0000-4000-8000-000000000001', 'verified')
on conflict (provider_id) do nothing;

-- بقية التجهيز كمالك القاعدة (تفاديًا لسياسات الإدراج الخاصة بكل مستخدم).
reset role;

insert into public.patient_profiles (profile_id, allergies, chronic_conditions, medical_share_consent)
values ('f0000000-0000-4000-8000-000000000005', 'بنسلين', 'سكري', true),
       ('f0000000-0000-4000-8000-000000000006', 'لا يوجد', 'لا يوجد', true)
on conflict (profile_id) do nothing;

insert into public.patient_addresses (patient_id, label, address_line, city, latitude, longitude, is_default)
values ('f0000000-0000-4000-8000-000000000005', 'البيت', 'شارع النيل 9', 'الإسكندرية', 31.2, 29.9, true)
on conflict do nothing;

insert into public.provider_services (id, provider_id, service_id, approval_status, is_active)
values ('f3000000-0000-4000-8000-000000000001', 'f2000000-0000-4000-8000-000000000001',
        (select id from public.services where code = 'wound_dressing'), 'approved', true)
on conflict (id) do nothing;

insert into public.provider_pricing (provider_service_id, amount_minor, currency, unit)
values ('f3000000-0000-4000-8000-000000000001', 25000, 'EGP', 'visit')
on conflict do nothing;

insert into public.bookings (
  id, patient_id, provider_id, provider_service_id, booking_type, status,
  scheduled_start, scheduled_end, patient_address_line, tracking_enabled,
  assigned_staff_profile_id, location_lat, location_lng
) values (
  'f4000000-0000-4000-8000-000000000001',
  'f0000000-0000-4000-8000-000000000005',
  'f2000000-0000-4000-8000-000000000001',
  'f3000000-0000-4000-8000-000000000001',
  'scheduled', 'requested',
  now() + interval '1 day', now() + interval '1 day 45 minutes',
  'شارع النيل 9', true,
  'f0000000-0000-4000-8000-000000000002', 31.2, 29.9
)
on conflict (id) do nothing;

update public.bookings set status = 'confirmed'
where id = 'f4000000-0000-4000-8000-000000000001';

set role authenticated;

-- الممرضة تسجّل نقطة تتبع (هي صاحبة مقدّم الخدمة)
select pg_temp.act_as('f0000000-0000-4000-8000-000000000004');
insert into public.booking_tracking (booking_id, recorded_by, latitude, longitude)
values ('f4000000-0000-4000-8000-000000000001', 'f0000000-0000-4000-8000-000000000004', 31.21, 29.91);

select pg_temp.assert_count(1, $$select count(*) from public.booking_tracking$$,
  'الممرضة ترى نقاطها أثناء الحجز النشط');

-- ---------------------------------------------------------------------------
-- 1) الطاقم: المعيَّن فقط
-- ---------------------------------------------------------------------------
select pg_temp.act_as('f0000000-0000-4000-8000-000000000003');
select pg_temp.assert_count(0, $$select count(*) from public.booking_tracking$$,
  'موظف غير معيَّن لا يرى نقاط التتبع');
select pg_temp.assert_count(0,
  $$select count(*) from public.booking_patient_medical('f4000000-0000-4000-8000-000000000001')$$,
  'موظف غير معيَّن لا يرى الحقول الطبية');
select pg_temp.assert_count(0, $$select count(*) from public.patient_profiles$$,
  'موظف غير معيَّن لا يقرأ صف الملف الطبي');

select pg_temp.act_as('f0000000-0000-4000-8000-000000000002');
select pg_temp.assert_count(1, $$select count(*) from public.booking_tracking$$,
  'الموظفة المعيَّنة ترى نقاط الحجز النشط');
select pg_temp.assert_count(1,
  $$select count(*) from public.booking_patient_medical('f4000000-0000-4000-8000-000000000001')$$,
  'الموظفة المعيَّنة ترى الحقول الطبية الدنيا');
select pg_temp.assert_count(0, $$select count(*) from public.patient_profiles$$,
  'الموظفة المعيَّنة لا تقرأ صف الملف الطبي كاملًا');

-- ---------------------------------------------------------------------------
-- 2) مريضة أخرى لا ترى شيئًا
-- ---------------------------------------------------------------------------
select pg_temp.act_as('f0000000-0000-4000-8000-000000000006');
select pg_temp.assert_count(0, $$select count(*) from public.booking_tracking$$,
  'مريضة أخرى لا ترى نقاط تتبع حجز غيرها');
select pg_temp.assert_count(0,
  $$select count(*) from public.booking_patient_medical('f4000000-0000-4000-8000-000000000001')$$,
  'مريضة أخرى لا ترى الحقول الطبية');

-- ---------------------------------------------------------------------------
-- 3) الممرضة تقفل مشاركة التتبع: لا نقاط لأحد
-- ---------------------------------------------------------------------------
reset role;
update public.providers set share_tracking = false
where id = 'f2000000-0000-4000-8000-000000000001';
set role authenticated;

select pg_temp.act_as('f0000000-0000-4000-8000-000000000005');
select pg_temp.assert_count(0, $$select count(*) from public.booking_tracking$$,
  'بإغلاق الممرضة لمشاركة التتبع لا تُعرض أي نقاط للمريضة');

select pg_temp.act_as('f0000000-0000-4000-8000-000000000004');
select pg_temp.expect_error($$
  insert into public.booking_tracking (booking_id, recorded_by, latitude, longitude)
  values ('f4000000-0000-4000-8000-000000000001', 'f0000000-0000-4000-8000-000000000004', 31.22, 29.92)
$$, 'لا تسجيل نقاط والمشاركة مغلقة');

reset role;
update public.providers set share_tracking = true
where id = 'f2000000-0000-4000-8000-000000000001';
set role authenticated;

-- ---------------------------------------------------------------------------
-- 4) بلا موافقة المريضة: لا حقول طبية للمعيَّنة
-- ---------------------------------------------------------------------------
reset role;
update public.patient_profiles set medical_share_consent = false
where profile_id = 'f0000000-0000-4000-8000-000000000005';
set role authenticated;

select pg_temp.act_as('f0000000-0000-4000-8000-000000000002');
select pg_temp.assert_count(0,
  $$select count(*) from public.booking_patient_medical('f4000000-0000-4000-8000-000000000001')$$,
  'بلا موافقة صريحة لا تُعرض الحقول الطبية');

reset role;
update public.patient_profiles set medical_share_consent = true
where profile_id = 'f0000000-0000-4000-8000-000000000005';
set role authenticated;

-- ---------------------------------------------------------------------------
-- 5) انتهاء الحجز: النقاط تُحذف، ولا حقول طبية بعد الانتهاء
-- ---------------------------------------------------------------------------
reset role;
insert into public.booking_tracking (booking_id, recorded_by, latitude, longitude)
values ('f4000000-0000-4000-8000-000000000001', 'f0000000-0000-4000-8000-000000000004', 31.23, 29.93);
set role authenticated;

-- إكمال الحجز من طرف مقدّم الخدمة (الممرضة)
select pg_temp.act_as('f0000000-0000-4000-8000-000000000004');
update public.bookings set status = 'in_progress'
where id = 'f4000000-0000-4000-8000-000000000001';
update public.bookings set status = 'completed'
where id = 'f4000000-0000-4000-8000-000000000001';

select pg_temp.act_as('f0000000-0000-4000-8000-000000000002');

select pg_temp.assert_count(0, $$select count(*) from public.booking_tracking$$,
  'بانتهاء الحجز لا تُعرض أي نقاط تتبع');
select pg_temp.assert_count(0,
  $$select count(*) from public.booking_patient_medical('f4000000-0000-4000-8000-000000000001')$$,
  'بانتهاء الحجز لا تُعرض الحقول الطبية');

reset role;
select pg_temp.assert_count(0,
  $$select count(*) from public.booking_tracking
     where booking_id = 'f4000000-0000-4000-8000-000000000001'$$,
  'نقاط التتبع تُحذف فعليًا عند انتهاء الحجز');

-- الاحتفاظ: بقايا حجز منتهٍ قديم تُحذف بالدالة الدورية
insert into public.booking_tracking (booking_id, recorded_by, latitude, longitude, recorded_at)
values ('f4000000-0000-4000-8000-000000000001', 'f0000000-0000-4000-8000-000000000004',
        31.24, 29.94, now() - interval '3 days');
update public.bookings set completed_at = now() - interval '2 days'
where id = 'f4000000-0000-4000-8000-000000000001';

set role authenticated;
select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');
select public.purge_booking_tracking();
reset role;
select pg_temp.assert_count(0,
  $$select count(*) from public.booking_tracking
     where booking_id = 'f4000000-0000-4000-8000-000000000001'$$,
  'سياسة الاحتفاظ تحذف نقاط الحجز المنتهي بعد 24 ساعة');

-- ---------------------------------------------------------------------------
-- 6) المسافة نطاق تقريبي على السيرفر، ولا تُقبل إحداثيات من العميل
-- ---------------------------------------------------------------------------
select pg_temp.assert_count(0,
  $$select count(*) from pg_proc p
     join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public' and p.proname = 'search_providers'
      and 'double precision' = any (p.proargtypes::regtype[]::text[])$$,
  'دالة البحث لا تقبل أي إحداثيات من العميل');

select pg_temp.act_as('f0000000-0000-4000-8000-000000000005');
select pg_temp.assert_count(1,
  $$select count(*) from public.search_providers(null, null, null, null, null, 'best', 50)
     where distance_band in ('0-2', '2-5')$$,
  'المسافة تُعرض كنطاق تقريبي محسوب على السيرفر');

-- ---------------------------------------------------------------------------
-- 7) الإسناد: موظف نشط من نفس المؤسسة فقط
-- ---------------------------------------------------------------------------
reset role;
insert into public.institution_staff (institution_id, profile_id, title) values
  ('f1000000-0000-4000-8000-000000000001', 'f0000000-0000-4000-8000-000000000002', 'منسّقة'),
  ('f1000000-0000-4000-8000-000000000001', 'f0000000-0000-4000-8000-000000000003', 'موظف')
on conflict do nothing;

set role authenticated;
select pg_temp.act_as('f0000000-0000-4000-8000-000000000002');

update public.bookings
   set assigned_staff_profile_id = 'f0000000-0000-4000-8000-000000000003'
 where id = 'f4000000-0000-4000-8000-000000000001';

select pg_temp.assert_count(1,
  $$select count(*) from public.bookings
     where id = 'f4000000-0000-4000-8000-000000000001'
       and assigned_staff_profile_id = 'f0000000-0000-4000-8000-000000000003'$$,
  'موظف المؤسسة يسند الحجز لزميل نشط في نفس المؤسسة');

select pg_temp.expect_error(
  $$update public.bookings
       set assigned_staff_profile_id = 'f0000000-0000-4000-8000-000000000004'
     where id = 'f4000000-0000-4000-8000-000000000001'$$,
  'الإسناد لملف ليس من طاقم المؤسسة');

select pg_temp.assert_count(1,
  $$select count(*) from public.bookings
     where id = 'f4000000-0000-4000-8000-000000000001'
       and assigned_staff_profile_id = 'f0000000-0000-4000-8000-000000000003'$$,
  'الإسناد المرفوض لم يغيّر الصف');

-- ---------------------------------------------------------------------------
-- 8) البيانات الطبية تبقى محفوظة بعد انتهاء الحجز؛ اللي يتقفل هو الوصول
-- ---------------------------------------------------------------------------
reset role;
select pg_temp.assert_count(1,
  $$select count(*) from public.patient_profiles
     where profile_id = 'f0000000-0000-4000-8000-000000000005'
       and allergies is not null
       and chronic_conditions is not null$$,
  'البيانات الطبية محفوظة بعد انتهاء الحجز ولا تُمسح');

set role authenticated;

-- المريضة تقرأ ملفها في أي وقت، قبل الحجز وبعده.
select pg_temp.act_as('f0000000-0000-4000-8000-000000000005');
select pg_temp.assert_count(1, $$select count(*) from public.patient_profiles$$,
  'المريضة تقرأ ملفها الطبي بعد انتهاء الحجز');

-- الإدارة تقرأ الملف كاملًا.
select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');
select pg_temp.assert_count(1,
  $$select count(*) from public.patient_profiles
     where profile_id = 'f0000000-0000-4000-8000-000000000005'$$,
  'الإدارة تقرأ الملف الطبي بعد انتهاء الحجز');

-- حجز متابعة للمريضة نفسها: يفتح الوصول من جديد أثناء الحجز الجديد فقط.
reset role;
insert into public.bookings (
  id, patient_id, provider_id, provider_service_id, booking_type, status,
  scheduled_start, scheduled_end, patient_address_line
) values (
  'f4000000-0000-4000-8000-000000000002',
  'f0000000-0000-4000-8000-000000000005',
  'f2000000-0000-4000-8000-000000000001',
  'f3000000-0000-4000-8000-000000000001',
  'scheduled', 'requested',
  now() + interval '3 days', now() + interval '3 days 45 minutes',
  'شارع النيل 9'
)
on conflict (id) do nothing;

update public.bookings set status = 'confirmed'
where id = 'f4000000-0000-4000-8000-000000000002';

set role authenticated;

select pg_temp.act_as('f0000000-0000-4000-8000-000000000004');
select pg_temp.assert_count(1,
  $$select count(*) from public.booking_patient_medical('f4000000-0000-4000-8000-000000000002')$$,
  'حجز المتابعة يفتح الحقول الطبية للممرضة من جديد');

select pg_temp.act_as('f0000000-0000-4000-8000-000000000002');
select pg_temp.assert_count(0,
  $$select count(*) from public.booking_patient_medical('f4000000-0000-4000-8000-000000000002')$$,
  'الإسناد على حجز قديم لا يفتح الوصول على حجز جديد');

-- انتهاء حجز المتابعة: الوصول يتقفل والبيانات تبقى.
reset role;
update public.bookings set status = 'in_progress'
where id = 'f4000000-0000-4000-8000-000000000002';
update public.bookings set status = 'completed'
where id = 'f4000000-0000-4000-8000-000000000002';

set role authenticated;
select pg_temp.act_as('f0000000-0000-4000-8000-000000000004');
select pg_temp.assert_count(0,
  $$select count(*) from public.booking_patient_medical('f4000000-0000-4000-8000-000000000002')$$,
  'بانتهاء حجز المتابعة يتقفل الوصول الطبي');

reset role;
select pg_temp.assert_count(1,
  $$select count(*) from public.patient_profiles
     where profile_id = 'f0000000-0000-4000-8000-000000000005'$$,
  'البيانات الطبية باقية بعد كل الحجوزات — الوصول هو اللي يتقفل لا التخزين');

select 'SECURITY HARDENING TESTS PASSED' as result;
