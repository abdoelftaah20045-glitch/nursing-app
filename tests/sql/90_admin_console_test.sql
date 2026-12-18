-- ============================================================================
-- 90_admin_console_test.sql — صلاحيات لوحة الأدمن وسجل التدقيق والدعم
-- يتحقق أن: الأدمن فقط يرى السجل ويستدعي عملياته، وأن صاحب التذكرة لا يرى
-- الملاحظات الداخلية، وأن الرفض بلا سبب مرفوض، وأن الإغلاق لا يحذف شيئًا.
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

create or replace function pg_temp.assert_rejects(p_query text, p_label text)
returns void language plpgsql as $$
begin
  execute p_query;
  raise exception 'FAIL: % — كان يجب أن يُرفض', p_label;
exception
  when others then
    if sqlstate = 'P0001' then raise; end if;
    null;
end $$;

create or replace function pg_temp.assert_fails(p_query text, p_label text)
returns void language plpgsql as $$
begin
  execute p_query;
  raise exception 'FAIL: % — كان يجب أن يُرفض', p_label;
exception
  when insufficient_privilege then null;
  when others then
    if sqlstate = '42501' then return; end if;
    raise;
end $$;

insert into auth.users (id, email, raw_user_meta_data) values
  ('a9000000-0000-4000-8000-000000000001', 'admin.ticket.patient@test.local',
   '{"full_name":"مريضة الدعم","requested_role":"patient"}'),
  ('a9000000-0000-4000-8000-000000000002', 'admin.ticket.nurse@test.local',
   '{"full_name":"ممرضة التوثيق","requested_role":"nurse"}')
on conflict (id) do nothing;

insert into public.patient_profiles (profile_id)
values ('a9000000-0000-4000-8000-000000000001')
on conflict (profile_id) do nothing;

insert into public.providers (id, kind, profile_id, display_name, status)
values ('a8000000-0000-4000-8000-000000000001', 'nurse',
        'a9000000-0000-4000-8000-000000000002', 'ممرضة التوثيق', 'pending_review')
on conflict (id) do nothing;

insert into public.documents (
  id, owner_profile_id, document_type, storage_path, mime_type, byte_size, status
) values (
  'a7000000-0000-4000-8000-000000000001',
  'a9000000-0000-4000-8000-000000000002',
  'nursing_license',
  'a9000000-0000-4000-8000-000000000002/license.pdf',
  'application/pdf', 1024, 'pending'
)
on conflict (id) do nothing;

insert into public.support_tickets (id, opened_by, category, subject)
values (
  'a6000000-0000-4000-8000-000000000001',
  'a9000000-0000-4000-8000-000000000001',
  'booking', 'الحجز اتأخر'
)
on conflict (id) do nothing;

set role authenticated;

-- 1) مريضة عادية: لا ترى سجل التدقيق، ولا تستطيع استدعاء عمليات الأدمن.
select pg_temp.act_as('a9000000-0000-4000-8000-000000000001');
select pg_temp.assert_count(0,
  $$select count(*) from public.admin_audit_log$$,
  'المستخدم العادي لا يرى سجل التدقيق');

select pg_temp.assert_fails(
  $$select public.admin_set_provider_status('a8000000-0000-4000-8000-000000000001', 'approved', null)$$,
  'المستخدم العادي لا يعتمد مقدّم خدمة');

select pg_temp.assert_fails(
  $$select public.admin_review_document('a7000000-0000-4000-8000-000000000001', 'verified', null)$$,
  'المستخدم العادي لا يراجع مستندًا');

-- 2) صاحبة التذكرة ترى تذكرتها فقط، ولا ترى الملاحظات الداخلية.
select pg_temp.assert_count(1,
  $$select count(*) from public.support_tickets$$,
  'صاحبة التذكرة ترى تذكرتها');
select pg_temp.assert_count(0,
  $$select count(*) from public.support_ticket_messages where is_internal$$,
  'صاحبة التذكرة لا ترى الملاحظات الداخلية');

-- 3) الأدمن: يعتمد مقدّم الخدمة، يراجع المستند، يرد على التذكرة، ويُسجّل كل ذلك.
reset role;
set role authenticated;
select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');

select pg_temp.assert_count(0,
  $$select count(*) from public.admin_audit_log$$,
  'سجل التدقيق فارغ قبل أول عملية إدارية');

select public.admin_set_provider_status('a8000000-0000-4000-8000-000000000001', 'approved', null);
select public.admin_review_document('a7000000-0000-4000-8000-000000000001', 'verified', null);
select public.admin_update_ticket('a6000000-0000-4000-8000-000000000001', 'in_review', null);

insert into public.support_ticket_messages (ticket_id, author_profile_id, body, is_internal)
values ('a6000000-0000-4000-8000-000000000001',
        'a0000000-0000-4000-8000-000000000001',
        'ملاحظة داخلية: تم التواصل مع الممرضة', true);

select pg_temp.assert_count(1,
  $$select count(*) from public.documents
     where id = 'a7000000-0000-4000-8000-000000000001' and status = 'verified'$$,
  'الأدمن اعتمد المستند');
select pg_temp.assert_count(1,
  $$select count(*) from public.providers
     where id = 'a8000000-0000-4000-8000-000000000001' and status = 'approved'$$,
  'الأدمن اعتمد مقدّم الخدمة');
select pg_temp.assert_count(3,
  $$select count(*) from public.admin_audit_log$$,
  'كل عملية إدارية سُجّلت في التدقيق');

-- 4) الرفض بلا سبب يُرفض.
select pg_temp.assert_rejects(
  $$select public.admin_review_document('a7000000-0000-4000-8000-000000000001', 'rejected', null)$$,
  'رفض مستند بلا سبب مرفوض');

select pg_temp.assert_rejects(
  $$select public.admin_set_provider_status('a8000000-0000-4000-8000-000000000001', 'suspended', ' ')$$,
  'تعليق مقدّم خدمة بلا سبب مرفوض');

-- 5) صاحبة التذكرة لا ترى الملاحظة الداخلية بعد كتابتها.
select pg_temp.act_as('a9000000-0000-4000-8000-000000000001');
select pg_temp.assert_count(0,
  $$select count(*) from public.support_ticket_messages where is_internal$$,
  'الملاحظة الداخلية محجوبة عن صاحبة التذكرة');

select pg_temp.assert_fails(
  $$insert into public.support_ticket_messages (ticket_id, author_profile_id, body, is_internal)
    values ('a6000000-0000-4000-8000-000000000001',
            'a9000000-0000-4000-8000-000000000001', 'محاولة ملاحظة داخلية', true)$$,
  'صاحبة التذكرة لا تكتب ملاحظة داخلية');

-- 6) الإغلاق لا يحذف التذكرة ولا رسائلها.
select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');
select public.admin_update_ticket('a6000000-0000-4000-8000-000000000001', 'closed', null);
select pg_temp.assert_count(1,
  $$select count(*) from public.support_tickets
     where id = 'a6000000-0000-4000-8000-000000000001' and status = 'closed'$$,
  'إغلاق التذكرة لا يحذفها');
select pg_temp.assert_count(1,
  $$select count(*) from public.support_ticket_messages
     where ticket_id = 'a6000000-0000-4000-8000-000000000001'$$,
  'إغلاق التذكرة لا يحذف رسائلها');

-- 7) الإحصائيات: الأدمن يقرأها، والمستخدم العادي لا يرى أرقام المنصة كاملة
--    لأن العرض security_invoker فيمرّ على RLS الحجوزات والمستندات.
select pg_temp.assert_count(1,
  $$select count(*) from public.admin_platform_stats$$,
  'الأدمن يقرأ إحصائيات المنصة');
