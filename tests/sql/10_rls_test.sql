-- ============================================================================
-- 10_rls_test.sql — اختبارات العزل والصلاحيات
-- يعمل على قاعدة فارغة بعد تطبيق كل ملفات sql/. أي فشل يوقف التنفيذ برسالة
-- تبدأ بـ FAIL. هذا الملف لا يُشغَّل على Supabase أبدًا.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- أدوات الاختبار
-- ---------------------------------------------------------------------------
create or replace function pg_temp.act_as(p_profile uuid)
returns void language sql as $$
  select set_config('request.jwt.claims',
                    json_build_object('sub', p_profile::text, 'role', 'authenticated')::text, true),
         set_config('request.jwt.claim.sub', p_profile::text, true)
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
-- تجهيز البيانات (بصلاحية المالك، قبل تفعيل RLS على الجلسة)
-- ---------------------------------------------------------------------------
insert into auth.users (id, email, raw_user_meta_data) values
  ('a0000000-0000-4000-8000-000000000001', 'super@test.local',   '{"full_name":"مشرف المنصة"}'),
  ('a0000000-0000-4000-8000-000000000002', 'staff.a@test.local', '{"full_name":"موظفة وكالة أ"}'),
  ('a0000000-0000-4000-8000-000000000003', 'nurse.a@test.local', '{"full_name":"ممرض وكالة أ","requested_role":"nurse"}'),
  ('a0000000-0000-4000-8000-000000000004', 'patient@test.local', '{"full_name":"مريض أول","requested_role":"patient"}'),
  ('a0000000-0000-4000-8000-000000000005', 'patient2@test.local','{"full_name":"مريض ثانٍ","requested_role":"patient"}'),
  ('a0000000-0000-4000-8000-000000000006', 'staff.b@test.local', '{"full_name":"موظف مستشفى ب"}'),
  ('a0000000-0000-4000-8000-000000000007', 'nurse.b@test.local', '{"full_name":"ممرض مستقل","requested_role":"nurse"}');

insert into public.institutions (id, name, type, status, created_by) values
  ('b0000000-0000-4000-8000-000000000001', 'وكالة أ', 'agency', 'active', 'a0000000-0000-4000-8000-000000000001'),
  ('b0000000-0000-4000-8000-000000000002', 'مستشفى ب', 'hospital', 'active', 'a0000000-0000-4000-8000-000000000001');

-- أدوار المرضى والممرضين تأتي تلقائيًا من بيانات التسجيل؛ هنا فقط أدوار الطاقم.
insert into public.user_roles (profile_id, role, institution_id) values
  ('a0000000-0000-4000-8000-000000000001', 'super_admin', null),
  ('a0000000-0000-4000-8000-000000000002', 'agency_staff', 'b0000000-0000-4000-8000-000000000001'),
  ('a0000000-0000-4000-8000-000000000006', 'hospital_staff', 'b0000000-0000-4000-8000-000000000002');

-- الممرض في وكالة أ: دوره nurse من التسجيل، ونربطه بالوكالة (توظيف).
insert into public.user_roles (profile_id, role, institution_id) values
  ('a0000000-0000-4000-8000-000000000003', 'nurse', 'b0000000-0000-4000-8000-000000000001');

-- ---------------------------------------------------------------------------
-- من هنا: كل شيء بصلاحية مستخدم مسجّل، والمشرف العام يجهّز مقدّمي الخدمة
-- ---------------------------------------------------------------------------
begin;
set local role authenticated;
select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');

insert into public.providers (id, kind, profile_id, institution_id, display_name, status, is_accepting_bookings) values
  ('c0000000-0000-4000-8000-000000000001', 'nurse', 'a0000000-0000-4000-8000-000000000003',
   'b0000000-0000-4000-8000-000000000001', 'ممرض وكالة أ', 'approved', true),
  ('c0000000-0000-4000-8000-000000000002', 'nurse', 'a0000000-0000-4000-8000-000000000007',
   null, 'ممرض مستقل', 'approved', true),
  ('c0000000-0000-4000-8000-000000000003', 'institution', null,
   'b0000000-0000-4000-8000-000000000002', 'مستشفى ب', 'approved', true);

insert into public.provider_services (id, provider_id, service_id, approval_status) values
  ('d0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000001',
   (select id from public.services where code = 'wound_dressing'), 'approved'),
  ('d0000000-0000-4000-8000-000000000002', 'c0000000-0000-4000-8000-000000000002',
   (select id from public.services where code = 'wound_dressing'), 'approved'),
  ('d0000000-0000-4000-8000-000000000003', 'c0000000-0000-4000-8000-000000000003',
   (select id from public.services where code = 'wound_dressing'), 'approved');

insert into public.provider_pricing (provider_service_id, amount_minor, currency, unit) values
  ('d0000000-0000-4000-8000-000000000001', 25000, 'EGP', 'visit'),
  ('d0000000-0000-4000-8000-000000000002', 30000, 'EGP', 'visit'),
  ('d0000000-0000-4000-8000-000000000003', 40000, 'EGP', 'visit');

insert into public.commission_rules (scope, rate_bps, currency) values ('platform', 1200, 'EGP');

insert into public.availability_rules (provider_id, weekday, start_time, end_time) values
  ('c0000000-0000-4000-8000-000000000001', 0, '09:00', '17:00');

-- ---------------------------------------------------------------------------
-- المريض يحجز: السعر والعمولة والمؤسسة تُنسخ من قاعدة البيانات لا من التطبيق
-- ---------------------------------------------------------------------------
select pg_temp.act_as('a0000000-0000-4000-8000-000000000004');

insert into public.bookings (
  id, patient_id, provider_id, provider_service_id, booking_type,
  scheduled_start, scheduled_end, price_minor, commission_rate_bps, patient_address_line
) values (
  'f0000000-0000-4000-8000-000000000001',
  'a0000000-0000-4000-8000-000000000004',
  'c0000000-0000-4000-8000-000000000001',
  'd0000000-0000-4000-8000-000000000001',
  'scheduled',
  now() + interval '1 day', now() + interval '1 day 45 minutes',
  1, 9999, 'شارع النيل 12'
);

select pg_temp.assert_value('25000',
  $$select price_minor::text from public.bookings where id = 'f0000000-0000-4000-8000-000000000001'$$,
  'السعر يأتي من جدول الأسعار وليس من التطبيق');

select pg_temp.assert_value('1200',
  $$select commission_rate_bps::text from public.bookings where id = 'f0000000-0000-4000-8000-000000000001'$$,
  'العمولة تأتي من قاعدة العمولة');

select pg_temp.assert_value('b0000000-0000-4000-8000-000000000001',
  $$select institution_id::text from public.bookings where id = 'f0000000-0000-4000-8000-000000000001'$$,
  'المؤسسة تُشتق من مقدّم الخدمة');

select pg_temp.assert_value('requested',
  $$select status::text from public.bookings where id = 'f0000000-0000-4000-8000-000000000001'$$,
  'الحجز يبدأ بحالة requested');

select pg_temp.expect_error($$
  insert into public.bookings (patient_id, provider_id, provider_service_id, booking_type)
  values ('a0000000-0000-4000-8000-000000000005',
          'c0000000-0000-4000-8000-000000000001',
          'd0000000-0000-4000-8000-000000000001', 'immediate')
$$, 'المريض لا يستطيع الحجز باسم مريض آخر');

select pg_temp.expect_error($$
  insert into public.bookings (patient_id, provider_id, provider_service_id, booking_type, status)
  values ('a0000000-0000-4000-8000-000000000004',
          'c0000000-0000-4000-8000-000000000001',
          'd0000000-0000-4000-8000-000000000001', 'immediate', 'confirmed')
$$, 'لا يمكن إنشاء حجز مؤكَّد من التطبيق');

-- المريض لا يؤكد حجزه بنفسه
select pg_temp.expect_error($$
  update public.bookings set status = 'confirmed'
  where id = 'f0000000-0000-4000-8000-000000000001'
$$, 'المريض لا يستطيع تأكيد الحجز');

select pg_temp.assert_value('requested',
  $$select status::text from public.bookings where id = 'f0000000-0000-4000-8000-000000000001'$$,
  'المريض لا يستطيع تأكيد الحجز');

-- ---------------------------------------------------------------------------
-- عزل الملفات الشخصية
-- ---------------------------------------------------------------------------
select pg_temp.assert_count(2, $$select count(*) from public.profiles$$,
  'المريض يرى ملفه وملف الممرض الذي حجز معه فقط');
select pg_temp.assert_count(0,
  $$select count(*) from public.profiles where id = 'a0000000-0000-4000-8000-000000000005'$$,
  'المريض لا يرى مريضًا آخر');
select pg_temp.assert_count(0,
  $$select count(*) from public.profiles where id = 'a0000000-0000-4000-8000-000000000002'$$,
  'المريض لا يرى موظفي الوكالة');
select pg_temp.assert_count(1, $$select count(*) from public.bookings$$,
  'المريض يرى حجزه فقط');
-- قرار المالك: المؤسسات المعتمدة تظهر في دليل عام يقرأه المرضى.
select pg_temp.assert_count(2, $$select count(*) from public.institutions$$,
  'المريض يرى المؤسسات المعتمدة فقط');

-- ---------------------------------------------------------------------------
-- الممرض: يرى حجزه، ويؤكد، ولا يرى مرضى آخرين
-- ---------------------------------------------------------------------------
select pg_temp.act_as('a0000000-0000-4000-8000-000000000003');

select pg_temp.assert_count(1, $$select count(*) from public.bookings$$,
  'الممرض يرى الحجز الموجه له');

update public.bookings set status = 'confirmed'
where id = 'f0000000-0000-4000-8000-000000000001';

select pg_temp.assert_value('confirmed',
  $$select status::text from public.bookings where id = 'f0000000-0000-4000-8000-000000000001'$$,
  'الممرض يؤكد الحجز');

select pg_temp.assert_count(1,
  $$select count(*) from public.profiles where id = 'a0000000-0000-4000-8000-000000000004'$$,
  'الممرض يرى ملف المريض صاحب الحجز');
select pg_temp.assert_count(0,
  $$select count(*) from public.profiles where id = 'a0000000-0000-4000-8000-000000000005'$$,
  'الممرض لا يرى مريضًا آخر');

-- ممرض آخر لا يرى هذا الحجز ولا يعدّله
select pg_temp.act_as('a0000000-0000-4000-8000-000000000007');
select pg_temp.assert_count(0, $$select count(*) from public.bookings$$,
  'ممرض آخر لا يرى حجز غيره');
update public.bookings set status = 'completed'
where id = 'f0000000-0000-4000-8000-000000000001';

select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');
select pg_temp.assert_value('confirmed',
  $$select status::text from public.bookings where id = 'f0000000-0000-4000-8000-000000000001'$$,
  'ممرض آخر لا يستطيع تعديل حجز غيره');

-- ---------------------------------------------------------------------------
-- موظفة الوكالة: ترى بيانات وكالتها فقط
-- ---------------------------------------------------------------------------
select pg_temp.act_as('a0000000-0000-4000-8000-000000000002');

-- الدليل العام يعرض المؤسسات المعتمدة للجميع، وتبقى بيانات الوكالة الداخلية معزولة.
select pg_temp.assert_count(2, $$select count(*) from public.institutions$$,
  'موظفة الوكالة ترى وكالتها مع الدليل العام للمؤسسات المعتمدة');
select pg_temp.assert_count(1, $$select count(*) from public.bookings$$,
  'موظفة الوكالة ترى حجز ممرضها');
select pg_temp.assert_count(1,
  $$select count(*) from public.profiles where id = 'a0000000-0000-4000-8000-000000000003'$$,
  'موظفة الوكالة ترى ملف ممرضها');
select pg_temp.assert_count(0,
  $$select count(*) from public.profiles where id = 'a0000000-0000-4000-8000-000000000004'$$,
  'موظفة الوكالة لا ترى ملف المريض');
-- أسعار مقدّمي الخدمة المعتمدين معلنة للمرضى، لكن تعديلها مقصور على إدارة مقدّم الخدمة
select pg_temp.assert_count(0,
  $$with upd as (
      update public.provider_pricing set amount_minor = 1
      where provider_service_id = 'd0000000-0000-4000-8000-000000000003'
      returning 1
    ) select count(*) from upd$$,
  'موظفة الوكالة لا تعدّل أسعار مستشفى آخر');

select pg_temp.expect_error($$
  insert into public.institutions (name, type) values ('وكالة مزيفة', 'agency')
$$, 'موظفة الوكالة لا تنشئ مؤسسة');

-- موظف مستشفى ب لا يرى بيانات وكالة أ
select pg_temp.act_as('a0000000-0000-4000-8000-000000000006');
select pg_temp.assert_count(2, $$select count(*) from public.institutions$$,
  'موظف المستشفى يرى مؤسسته مع الدليل العام للمؤسسات المعتمدة');
select pg_temp.assert_count(0, $$select count(*) from public.bookings$$,
  'موظف المستشفى لا يرى حجوزات وكالة أخرى');

-- ---------------------------------------------------------------------------
-- المستندات والتخزين الخاص
-- ---------------------------------------------------------------------------
select pg_temp.act_as('a0000000-0000-4000-8000-000000000004');

insert into public.documents (
  id, owner_profile_id, booking_id, document_type, storage_path, mime_type, byte_size
) values (
  'aa000000-0000-4000-8000-000000000001',
  'a0000000-0000-4000-8000-000000000004',
  'f0000000-0000-4000-8000-000000000001',
  'medical_report',
  'a0000000-0000-4000-8000-000000000004/report-1.pdf',
  'application/pdf', 12345
);

insert into storage.objects (bucket_id, name, owner) values
  ('documents', 'a0000000-0000-4000-8000-000000000004/report-1.pdf',
   'a0000000-0000-4000-8000-000000000004');

select pg_temp.assert_value('pending',
  $$select status::text from public.documents where id = 'aa000000-0000-4000-8000-000000000001'$$,
  'المستند يبدأ بحالة pending');

select pg_temp.expect_error($$
  insert into public.documents (owner_profile_id, document_type, storage_path, mime_type, byte_size)
  values ('a0000000-0000-4000-8000-000000000004', 'other',
          'a0000000-0000-4000-8000-000000000005/steal.pdf', 'application/pdf', 10)
$$, 'لا يمكن رفع مستند في مجلد شخص آخر');

-- مريض آخر لا يرى المستند ولا الملف
select pg_temp.act_as('a0000000-0000-4000-8000-000000000005');
select pg_temp.assert_count(0, $$select count(*) from public.documents$$,
  'مريض آخر لا يرى المستند');
select pg_temp.assert_count(0, $$select count(*) from storage.objects$$,
  'مريض آخر لا يرى الملف في المخزن');
select pg_temp.expect_error($$
  insert into storage.objects (bucket_id, name) values
    ('documents', 'a0000000-0000-4000-8000-000000000004/report-2.pdf')
$$, 'لا يمكن الرفع داخل مجلد شخص آخر');

-- الممرض المعالج يرى المستند والملف
select pg_temp.act_as('a0000000-0000-4000-8000-000000000003');
select pg_temp.assert_count(1, $$select count(*) from public.documents$$,
  'الممرض المعالج يرى مستند الحجز');
select pg_temp.assert_count(1, $$select count(*) from storage.objects$$,
  'الممرض المعالج يرى الملف عبر السياسة');

-- ---------------------------------------------------------------------------
-- سجل التدقيق
-- ---------------------------------------------------------------------------
select pg_temp.act_as('a0000000-0000-4000-8000-000000000004');
select pg_temp.assert_count(0, $$select count(*) from public.audit_logs$$,
  'المريض لا يرى سجل التدقيق');
select pg_temp.expect_error($$
  insert into public.audit_logs (action, entity_type) values ('insert', 'fake')
$$, 'لا يمكن الكتابة في سجل التدقيق من التطبيق');
select pg_temp.expect_error($$
  update public.audit_logs set action = 'delete'
$$, 'لا يمكن تعديل سجل التدقيق');

select pg_temp.act_as('a0000000-0000-4000-8000-000000000002');
select pg_temp.assert_value('true',
  $$select (count(*) > 0)::text from public.audit_logs
    where institution_id = 'b0000000-0000-4000-8000-000000000001'$$,
  'سجل تدقيق الوكالة موجود');
select pg_temp.assert_count(0,
  $$select count(*) from public.audit_logs where institution_id = 'b0000000-0000-4000-8000-000000000002'$$,
  'موظفة الوكالة لا ترى سجل مستشفى آخر');

-- ---------------------------------------------------------------------------
-- المشرف العام يرى كل شيء
-- ---------------------------------------------------------------------------
select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');
select pg_temp.assert_count(7, $$select count(*) from public.profiles$$,
  'المشرف العام يرى كل الملفات الشخصية');
select pg_temp.assert_count(2, $$select count(*) from public.institutions$$,
  'المشرف العام يرى كل المؤسسات');
select pg_temp.assert_count(1, $$select count(*) from public.bookings$$,
  'المشرف العام يرى الحجوزات');

rollback;

-- ---------------------------------------------------------------------------
-- غير المسجّل (anon) لا يصل إلى أي جدول
-- ---------------------------------------------------------------------------
begin;
set local role anon;
select pg_temp.expect_error($$select count(*) from public.services$$,
  'anon لا يقرأ كتالوج الخدمات');
select pg_temp.expect_error($$select count(*) from public.profiles$$,
  'anon لا يقرأ الملفات الشخصية');
rollback;

select 'RLS TESTS PASSED' as result;
