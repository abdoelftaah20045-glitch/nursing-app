-- ============================================================================
-- 20_phase3_test.sql — اختبارات الجداول الجديدة في المرحلة 3
-- (بيانات المريض، مؤهلات الممرض، اللقطة المالية، التتبع، الإشعارات، الشكاوى،
--  التقييمات، كتالوج الصلاحيات). يعمل على قاعدة فارغة بعد تطبيق sql/.
-- ============================================================================


create or replace function pg_temp.assert_value(p_expected text, p_query text, p_label text)
returns void language plpgsql as $$
declare
  v text;
begin
  execute p_query into v;
  if v is distinct from p_expected then
    raise exception 'FAIL: % — متوقع % ووجد %', p_label, p_expected, v;
  end if;
end $$;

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

insert into auth.users (id, email, raw_user_meta_data) values
  ('c1000000-0000-4000-8000-000000000001', 'super3@test.local',   '{"full_name":"مشرف"}'),
  ('c1000000-0000-4000-8000-000000000002', 'staff3@test.local',   '{"full_name":"موظفة وكالة"}'),
  ('c1000000-0000-4000-8000-000000000003', 'nurse3@test.local',   '{"full_name":"ممرضة","requested_role":"nurse"}'),
  ('c1000000-0000-4000-8000-000000000004', 'patient3@test.local', '{"full_name":"مريضة","requested_role":"patient"}'),
  ('c1000000-0000-4000-8000-000000000005', 'other3@test.local',   '{"full_name":"مريض آخر","requested_role":"patient"}');

insert into public.institutions (id, name, type, status) values
  ('c2000000-0000-4000-8000-000000000001', 'وكالة ج', 'agency', 'active');

insert into public.user_roles (profile_id, role, institution_id) values
  ('c1000000-0000-4000-8000-000000000001', 'super_admin', null),
  ('c1000000-0000-4000-8000-000000000002', 'agency_staff', 'c2000000-0000-4000-8000-000000000001'),
  ('c1000000-0000-4000-8000-000000000003', 'nurse', 'c2000000-0000-4000-8000-000000000001');

create or replace function pg_temp.act3(p_profile uuid)
returns void language sql as $$
  select set_config('request.jwt.claims',
                    json_build_object('sub', p_profile::text, 'role', 'authenticated')::text, true),
         set_config('request.jwt.claim.sub', p_profile::text, true)
$$;

begin;
set local role authenticated;
select pg_temp.act3('c1000000-0000-4000-8000-000000000001');

insert into public.providers (id, kind, profile_id, institution_id, display_name, status, is_accepting_bookings)
values ('c3000000-0000-4000-8000-000000000001', 'nurse',
        'c1000000-0000-4000-8000-000000000003', 'c2000000-0000-4000-8000-000000000001',
        'ممرضة وكالة ج', 'approved', true);

insert into public.provider_services (id, provider_id, service_id, approval_status)
values ('c4000000-0000-4000-8000-000000000001', 'c3000000-0000-4000-8000-000000000001',
        (select id from public.services where code = 'wound_dressing'), 'approved');

insert into public.provider_pricing (provider_service_id, amount_minor, currency, unit)
values ('c4000000-0000-4000-8000-000000000001', 20000, 'EGP', 'visit');

insert into public.commission_rules (scope, rate_bps, currency)
values ('platform', 1200, 'EGP');

insert into public.nurse_profiles (provider_id, years_experience, about, verification_status)
values ('c3000000-0000-4000-8000-000000000001', 8, 'خبرة في العناية بالجروح', 'verified');

insert into public.nurse_credentials (provider_id, kind, title, issuer, reference_number, verification_status)
values ('c3000000-0000-4000-8000-000000000001', 'license', 'ترخيص تمريض', 'وزارة الصحة',
        'EG-NUR-12345', 'verified');

-- المريضة: ملفها الطبي وعنوانها
select pg_temp.act3('c1000000-0000-4000-8000-000000000004');
insert into public.patient_profiles (profile_id, date_of_birth, gender, allergies, chronic_conditions)
values ('c1000000-0000-4000-8000-000000000004', '1990-05-01', 'female', 'بنسلين', 'ضغط');

insert into public.patient_addresses (patient_id, label, address_line, city, latitude, longitude, is_default)
values ('c1000000-0000-4000-8000-000000000004', 'البيت', 'شارع 9، المعادي', 'القاهرة', 29.96, 31.25, true);

-- حجز مجدول ثم تأكيده من الممرضة
insert into public.bookings (
  id, patient_id, provider_id, provider_service_id, booking_type,
  scheduled_start, scheduled_end, location_lat, location_lng, tracking_enabled
) values (
  'c5000000-0000-4000-8000-000000000001',
  'c1000000-0000-4000-8000-000000000004',
  'c3000000-0000-4000-8000-000000000001',
  'c4000000-0000-4000-8000-000000000001',
  'scheduled', now() + interval '2 hours', now() + interval '2 hours 45 minutes',
  29.96, 31.25, true
);

-- اللقطة المالية تُنشأ تلقائيًا وبالأرقام الصحيحة
select pg_temp.assert_value('20000',
  $$select service_price_minor::text from public.booking_financials
    where booking_id = 'c5000000-0000-4000-8000-000000000001'$$,
  'اللقطة المالية تُنشأ مع الحجز');

select pg_temp.assert_value('17600',
  $$select provider_net_minor::text from public.booking_financials
    where booking_id = 'c5000000-0000-4000-8000-000000000001'$$,
  'صافي الممرض = السعر − العمولة');

-- المريضة لا تعدّل اللقطة المالية ولا تقرأ ملف مريض آخر
select pg_temp.assert_count(0,
  $$with upd as (
      update public.booking_financials set service_price_minor = 1
      where booking_id = 'c5000000-0000-4000-8000-000000000001'
      returning 1
    ) select count(*) from upd$$,
  'المريضة لا تعدّل اللقطة المالية');

select pg_temp.assert_count(1, $$select count(*) from public.patient_profiles$$,
  'المريضة ترى ملفها الطبي فقط');
select pg_temp.assert_count(0,
  $$select count(*) from public.nurse_credentials$$,
  'المريضة لا ترى ترخيص الممرضة');

-- الممرضة: لا ترى الملف الطبي قبل موافقة المريضة، ثم تراه بعد الموافقة
select pg_temp.act3('c1000000-0000-4000-8000-000000000003');
select pg_temp.assert_count(0, $$select count(*) from public.patient_profiles$$,
  'لا تُكشف البيانات الطبية للممرضة قبل موافقة المريضة');

select pg_temp.act3('c1000000-0000-4000-8000-000000000004');
update public.patient_profiles set medical_share_consent = true
where profile_id = 'c1000000-0000-4000-8000-000000000004';

select pg_temp.act3('c1000000-0000-4000-8000-000000000003');
-- القراءة المباشرة للصف الكامل لم تعد مسموحة للطاقم؛ الحقول الدنيا فقط عبر الدالة.
select pg_temp.assert_count(0, $$select count(*) from public.patient_profiles$$,
  'الممرضة لا تقرأ صف الملف الطبي كاملًا حتى بعد الموافقة');
select pg_temp.assert_count(0,
  $$select count(*) from public.booking_patient_medical('c5000000-0000-4000-8000-000000000001')$$,
  'لا حقول طبية قبل تأكيد الحجز');
select pg_temp.assert_count(1, $$select count(*) from public.nurse_credentials$$,
  'الممرضة ترى ترخيصها');

update public.bookings set status = 'confirmed'
where id = 'c5000000-0000-4000-8000-000000000001';

-- بعد التأكيد وبالموافقة: الحقول الدنيا تظهر للممرضة المعالجة فقط.
select pg_temp.assert_count(1,
  $$select count(*) from public.booking_patient_medical('c5000000-0000-4000-8000-000000000001')$$,
  'الممرضة المعالجة ترى الحقول الطبية الدنيا بعد التأكيد والموافقة');

select pg_temp.assert_value('true',
  $$select (count(*) > 0)::text from public.booking_status_history
    where booking_id = 'c5000000-0000-4000-8000-000000000001' and to_status = 'confirmed'$$,
  'تغيير الحالة يُسجَّل في التاريخ');

-- التتبع: يحتاج تفعيل التتبع للحجز ومشاركة الممرضة الصريحة.
reset role;
update public.bookings set tracking_enabled = true
where id = 'c5000000-0000-4000-8000-000000000001';
update public.providers set share_tracking = true
where id = 'c3000000-0000-4000-8000-000000000001';
set role authenticated;

select pg_temp.act3('c1000000-0000-4000-8000-000000000003');
insert into public.booking_tracking (booking_id, recorded_by, latitude, longitude)
values ('c5000000-0000-4000-8000-000000000001', 'c1000000-0000-4000-8000-000000000003', 29.961, 31.251);

select pg_temp.act3('c1000000-0000-4000-8000-000000000005');
select pg_temp.expect_error($$
  insert into public.booking_tracking (booking_id, recorded_by, latitude, longitude)
  values ('c5000000-0000-4000-8000-000000000001', 'c1000000-0000-4000-8000-000000000005', 30.0, 31.0)
$$, 'مريض آخر لا يسجّل نقاط تتبع على حجز غيره');
select pg_temp.assert_count(0, $$select count(*) from public.booking_tracking$$,
  'مريض آخر لا يرى نقاط التتبع');

-- التقييم: ممنوع قبل الاكتمال
select pg_temp.act3('c1000000-0000-4000-8000-000000000004');
select pg_temp.expect_error($$
  insert into public.reviews (booking_id, patient_id, provider_id, rating, comment)
  values ('c5000000-0000-4000-8000-000000000001',
          'c1000000-0000-4000-8000-000000000004',
          'c3000000-0000-4000-8000-000000000001', 5, 'ممتازة')
$$, 'لا تقييم قبل اكتمال الخدمة');

-- الشكوى: المريضة تفتح شكوى، ومريض آخر لا يراها
insert into public.complaints (id, opened_by, booking_id, category, subject, description)
values ('c6000000-0000-4000-8000-000000000001', 'c1000000-0000-4000-8000-000000000004',
        'c5000000-0000-4000-8000-000000000001', 'service_quality', 'تأخر الموعد',
        'وصلت الممرضة متأخرة نصف ساعة عن الموعد المتفق عليه');

select pg_temp.assert_count(1, $$select count(*) from public.complaints$$,
  'صاحبة الشكوى تراها');
select pg_temp.assert_value('c2000000-0000-4000-8000-000000000001',
  $$select institution_id::text from public.complaints
    where id = 'c6000000-0000-4000-8000-000000000001'$$,
  'مؤسسة الشكوى تُشتق من الحجز');

select pg_temp.act3('c1000000-0000-4000-8000-000000000005');
select pg_temp.assert_count(0, $$select count(*) from public.complaints$$,
  'مريض آخر لا يرى الشكوى');

-- الإشعارات: صاحبها فقط، ولا يمكن تغيير نصها
select pg_temp.act3('c1000000-0000-4000-8000-000000000001');
insert into public.notifications (id, profile_id, category, title_key, body_params)
values ('c7000000-0000-4000-8000-000000000001', 'c1000000-0000-4000-8000-000000000004',
        'booking.confirmed', 'notificationBookingConfirmed', '{"booking":"BK-1"}'::jsonb);

select pg_temp.act3('c1000000-0000-4000-8000-000000000004');
select pg_temp.assert_count(1, $$select count(*) from public.notifications$$,
  'المستخدم يرى إشعاره');
update public.notifications set read_at = now() where id = 'c7000000-0000-4000-8000-000000000001';
select pg_temp.assert_value('true',
  $$select (read_at is not null)::text from public.notifications
    where id = 'c7000000-0000-4000-8000-000000000001'$$,
  'المستخدم يعلّم الإشعار كمقروء');
select pg_temp.expect_error($$
  update public.notifications set title_key = 'hacked' where id = 'c7000000-0000-4000-8000-000000000001'
$$, 'لا يمكن تغيير نص الإشعار');

-- كتالوج الصلاحيات: مقروء للجميع، والكتابة للمشرف العام
select pg_temp.assert_value('true',
  $$select (count(*) > 0)::text from public.permissions$$,
  'كتالوج الصلاحيات مقروء للمسجّلين');
select pg_temp.expect_error($$
  insert into public.permissions (code, description_ar, description_en)
  values ('fake.perm', 'وهمي', 'fake')
$$, 'لا يمكن إضافة صلاحية من التطبيق');

-- موظفة الوكالة: ترى شكاوى مؤسستها، ولا ترى ملف المريضة الطبي بلا حجز قائم معها؟
select pg_temp.act3('c1000000-0000-4000-8000-000000000002');
select pg_temp.assert_count(1, $$select count(*) from public.complaints$$,
  'موظفة الوكالة ترى شكوى مؤسستها');
select pg_temp.assert_count(1, $$select count(*) from public.nurse_credentials$$,
  'موظفة الوكالة ترى ترخيص ممرضتها');
-- بعد المراجعة الأمنية: موظفة الوكالة لا تقرأ صف الملف الطبي إلا لو كانت
-- معيَّنة على الحجز، وفي هذه الحالة تقرأ الحقول الدنيا فقط عبر الدالة.
select pg_temp.assert_count(0, $$select count(*) from public.patient_profiles$$,
  'موظفة الوكالة لا تقرأ صف الملف الطبي كاملًا ولو كان حجز قائم');
select pg_temp.assert_count(0,
  $$select count(*) from public.booking_patient_medical('c5000000-0000-4000-8000-000000000001')$$,
  'موظفة غير معيَّنة على الحجز لا ترى الحقول الطبية');

-- حتى المشرف العام لا يعدّل لقطة مالية (المُشغّل يمنع)
select pg_temp.act3('c1000000-0000-4000-8000-000000000001');
select pg_temp.assert_count(0,
  $$with upd as (
      update public.booking_financials set service_price_minor = 1
      where booking_id = 'c5000000-0000-4000-8000-000000000001'
      returning 1
    ) select count(*) from upd$$,
  'اللقطة المالية غير قابلة للتعديل حتى للمشرف العام');

-- المشرف العام يرى كل شيء
select pg_temp.act3('c1000000-0000-4000-8000-000000000001');
select pg_temp.assert_count(1, $$select count(*) from public.patient_profiles$$,
  'المشرف العام يرى كل الملفات الطبية القائمة');
select pg_temp.assert_value('true',
  $$select (count(*) >= 1)::text from public.booking_status_history$$,
  'المشرف العام يرى تاريخ الحالات');

rollback;

select 'PHASE 3 TESTS PASSED' as result;
