-- ============================================================================
-- 30_phase8_test.sql — اختبارات هيكل المؤسسة (المرحلة 8)
-- يتحقق من: تسجيل مؤسسة، عزل الفروع والطاقم والورديات والطلبات بين مؤسستين،
-- دوال الإضافة والإسناد، وأن الطلب يمر بحالاته المسموحة فقط.
-- يعمل على قاعدة فارغة بعد تطبيق sql/. أي فشل يوقف التنفيذ برسالة تبدأ بـ FAIL.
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
-- تجهيز الحسابات
-- ---------------------------------------------------------------------------
insert into auth.users (id, email, raw_user_meta_data) values
  ('c0000000-0000-4000-8000-000000000001', 'owner.c@test.local', '{"full_name":"صاحب وكالة ه"}'),
  ('c0000000-0000-4000-8000-000000000002', 'owner.d@test.local', '{"full_name":"صاحب مستشفى و"}'),
  ('c0000000-0000-4000-8000-000000000003', 'nurse.c@test.local', '{"full_name":"ممرض ج","requested_role":"nurse"}'),
  ('c0000000-0000-4000-8000-000000000004', 'patient.c@test.local', '{"full_name":"مريض ج","requested_role":"patient"}')
on conflict (id) do nothing;

insert into public.providers (id, kind, profile_id, display_name, status)
values ('c0000000-0000-4000-8000-0000000000aa', 'nurse',
        'c0000000-0000-4000-8000-000000000003', 'ممرض ج', 'draft')
on conflict (id) do nothing;

set role authenticated;

-- ---------------------------------------------------------------------------
-- 1) تسجيل مؤسسة ينشئ المؤسسة والدور والطاقم ومقدّم الخدمة
-- ---------------------------------------------------------------------------
select pg_temp.act_as('c0000000-0000-4000-8000-000000000001');
select public.register_institution('وكالة ه', 'agency', 'c@test.local', null, null, 'الإسكندرية');

select pg_temp.assert_count(1,
  $$ select count(*) from public.institutions where name = 'وكالة ه' $$,
  'تسجيل المؤسسة');
select pg_temp.assert_count(1,
  $$ select count(*) from public.user_roles
     where profile_id = 'c0000000-0000-4000-8000-000000000001' and role = 'agency_staff' $$,
  'دور الطاقم تلقائيًا');
select pg_temp.assert_count(1,
  $$ select count(*) from public.institution_staff
     where profile_id = 'c0000000-0000-4000-8000-000000000001' $$,
  'الطاقم تلقائيًا');
select pg_temp.assert_count(1,
  $$ select count(*) from public.providers
     where kind = 'institution' and display_name = 'وكالة ه' $$,
  'مقدّم خدمة للمؤسسة');

-- إزالة موظف: لا يمكن إزالة آخر موظف (لا يزال طاقم المؤسسة عضوًا واحدًا)
select pg_temp.expect_error($$
  select public.institution_remove_staff(
    (select id from public.institutions where name = 'وكالة ه'),
    'c0000000-0000-4000-8000-000000000001'
  )
$$, 'إزالة آخر موظف');

-- ---------------------------------------------------------------------------
-- 2) مؤسسة ثانية، والعزل بينهما
-- ---------------------------------------------------------------------------
select pg_temp.act_as('c0000000-0000-4000-8000-000000000002');
select public.register_institution('مستشفى و', 'hospital');

-- معرّفات المؤسستين في جدول مؤقت، لأن كل موظف لا يرى إلا مؤسسته.
reset role;
create temp table phase8_ids as
  select (select id from public.institutions where name = 'وكالة ه') as agency_id,
         (select id from public.institutions where name = 'مستشفى و') as hospital_id;
grant select on phase8_ids to authenticated;
set role authenticated;

-- الفروع: كل موظف يضيف في مؤسسته فقط
select pg_temp.act_as('c0000000-0000-4000-8000-000000000001');
insert into public.institution_branches (institution_id, name, city)
select id, 'فرع سموحة', 'الإسكندرية' from public.institutions where name = 'وكالة ه';

select pg_temp.expect_error($$
  insert into public.institution_branches (institution_id, name)
  values ((select hospital_id from phase8_ids), 'فرع مدسوس')
$$, 'إضافة فرع لمؤسسة أخرى');

select pg_temp.act_as('c0000000-0000-4000-8000-000000000002');
select pg_temp.assert_count(0,
  $$ select count(*) from public.institution_branches $$,
  'موظف د لا يرى فروع ج');
insert into public.institution_branches (institution_id, name)
select id, 'مبنى العيادات' from public.institutions where name = 'مستشفى و';

select pg_temp.act_as('c0000000-0000-4000-8000-000000000001');
select pg_temp.assert_count(1,
  $$ select count(*) from public.institution_branches $$,
  'موظف ج يرى فروعه فقط');

-- ---------------------------------------------------------------------------
-- 3) الطاقم: الإضافة بالبريد، منع الدور الخاطئ، ومنع الإزالة الأخيرة
-- ---------------------------------------------------------------------------
select public.institution_add_staff(
  (select id from public.institutions where name = 'وكالة ه'),
  'nurse.c@test.local',
  'agency_staff',
  'ممرضة'
);

select pg_temp.assert_count(2,
  $$ select count(*) from public.institution_staff $$,
  'الطاقم بعد الإضافة');

select pg_temp.expect_error($$
  select public.institution_add_staff(
    (select id from public.institutions where name = 'وكالة ه'),
    'owner.d@test.local',
    'hospital_staff'
  )
$$, 'دور مستشفى في وكالة');

select pg_temp.expect_error($$
  select public.institution_add_staff(
    (select id from public.institutions where name = 'وكالة ه'),
    'ghost@test.local',
    'agency_staff'
  )
$$, 'إضافة بريد غير مسجّل');

-- موظف من مؤسسة أخرى لا يستطيع إدارة طاقم ج
select pg_temp.act_as('c0000000-0000-4000-8000-000000000002');
select pg_temp.expect_error($$
  select public.institution_add_staff(
    (select agency_id from phase8_ids),
    'patient.c@test.local',
    'agency_staff'
  )
$$, 'إدارة طاقم مؤسسة أخرى');

select pg_temp.act_as('c0000000-0000-4000-8000-000000000001');
select public.institution_remove_staff(
  (select id from public.institutions where name = 'وكالة ه'),
  'c0000000-0000-4000-8000-000000000003'
);
select pg_temp.assert_count(1,
  $$ select count(*) from public.institution_staff $$,
  'الطاقم بعد الإزالة');

-- ---------------------------------------------------------------------------
-- 4) إسناد ممرض
-- ---------------------------------------------------------------------------
select public.institution_assign_nurse(
  (select id from public.institutions where name = 'وكالة ه'),
  'c0000000-0000-4000-8000-0000000000aa'
);
select pg_temp.assert_count(1,
  $$ select count(*) from public.institution_nurses
     where provider_id = 'c0000000-0000-4000-8000-0000000000aa'
       and institution_id = (select id from public.institutions where name = 'وكالة ه') $$,
  'إسناد الممرض للوكالة');

select pg_temp.expect_error($$
  select public.institution_assign_nurse(
    (select agency_id from phase8_ids),
    (select id from public.providers where kind = 'institution' and display_name = 'مستشفى و')
  )
$$, 'إسناد مؤسسة كممرض');

-- ---------------------------------------------------------------------------
-- 5) طلبات الخدمة: ينشئها المريض، يراها طاقم مؤسسته فقط
-- ---------------------------------------------------------------------------
select pg_temp.act_as('c0000000-0000-4000-8000-000000000004');
insert into public.institution_service_requests (institution_id, patient_profile_id, notes)
values ((select agency_id from phase8_ids),
        'c0000000-0000-4000-8000-000000000004',
        'مطلوب تغيير ضماد');

select pg_temp.expect_error($$
  insert into public.institution_service_requests (institution_id, patient_profile_id, status)
  values ((select agency_id from phase8_ids),
          'c0000000-0000-4000-8000-000000000004',
          'scheduled')
$$, 'المريض لا يبدأ الطلب بحالة مجدولة');

select pg_temp.act_as('c0000000-0000-4000-8000-000000000002');
select pg_temp.assert_count(0,
  $$ select count(*) from public.institution_service_requests $$,
  'مؤسسة أخرى لا ترى الطلب');

select pg_temp.act_as('c0000000-0000-4000-8000-000000000001');
select pg_temp.assert_count(1,
  $$ select count(*) from public.institution_service_requests $$,
  'المؤسسة ترى طلبها');

select public.institution_assign_request(
  (select id from public.institution_service_requests limit 1),
  'c0000000-0000-4000-8000-0000000000aa'
);
select pg_temp.assert_count(1,
  $$ select count(*) from public.institution_service_requests where status = 'assigned' $$,
  'إسناد الطلب لممرض');

-- ---------------------------------------------------------------------------
-- 6) الورديات: الطاقم يرى ورديات مؤسسته، والعضو يرى ورديته
-- ---------------------------------------------------------------------------
insert into public.institution_shifts (institution_id, profile_id, starts_at, ends_at)
values ((select agency_id from phase8_ids),
        'c0000000-0000-4000-8000-000000000001',
        now() + interval '1 day', now() + interval '1 day 8 hours');

select pg_temp.act_as('c0000000-0000-4000-8000-000000000002');
select pg_temp.assert_count(0,
  $$ select count(*) from public.institution_shifts $$,
  'مؤسسة أخرى لا ترى الورديات');

-- وردية للممرضة نفسها: تراها هي، ولا ترى وردية غيرها
select pg_temp.act_as('c0000000-0000-4000-8000-000000000001');
insert into public.institution_shifts (institution_id, profile_id, starts_at, ends_at)
values ((select agency_id from phase8_ids),
        'c0000000-0000-4000-8000-000000000003',
        now() + interval '2 days', now() + interval '2 days 6 hours');

select pg_temp.act_as('c0000000-0000-4000-8000-000000000003');
select pg_temp.assert_count(1,
  $$ select count(*) from public.institution_shifts $$,
  'العضو يرى ورديته');

select 'PHASE 8 TESTS PASSED' as result;
