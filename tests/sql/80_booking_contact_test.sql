-- ============================================================================
-- 80_booking_contact_test.sql — رقم مقدّم الخدمة بعد القبول فقط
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

insert into auth.users (id, email, raw_user_meta_data) values
  ('b1000000-0000-4000-8000-000000000001', 'contact.nurse@test.local', '{"full_name":"ممرضة","requested_role":"nurse"}'),
  ('b1000000-0000-4000-8000-000000000002', 'contact.patient@test.local', '{"full_name":"مريضة","requested_role":"patient"}'),
  ('b1000000-0000-4000-8000-000000000003', 'contact.other@test.local', '{"full_name":"مريض آخر","requested_role":"patient"}')
on conflict (id) do nothing;

update public.profiles set phone = '+201000000001'
where id = 'b1000000-0000-4000-8000-000000000001';

set role authenticated;
select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');

insert into public.providers (id, kind, profile_id, display_name, status, is_accepting_bookings)
values ('b2000000-0000-4000-8000-000000000001', 'nurse', 'b1000000-0000-4000-8000-000000000001',
        'ممرضة التواصل', 'approved', true)
on conflict (id) do nothing;

insert into public.provider_services (id, provider_id, service_id, approval_status, is_active)
values ('b3000000-0000-4000-8000-000000000001', 'b2000000-0000-4000-8000-000000000001',
        (select id from public.services where code = 'wound_dressing'), 'approved', true)
on conflict (id) do nothing;

insert into public.provider_pricing (provider_service_id, amount_minor, currency, unit)
values ('b3000000-0000-4000-8000-000000000001', 20000, 'EGP', 'visit')
on conflict do nothing;

reset role;

insert into public.patient_profiles (profile_id) values
  ('b1000000-0000-4000-8000-000000000002'),
  ('b1000000-0000-4000-8000-000000000003')
on conflict (profile_id) do nothing;

insert into public.bookings (
  id, patient_id, provider_id, provider_service_id, booking_type, status,
  scheduled_start, scheduled_end, patient_address_line
) values (
  'b4000000-0000-4000-8000-000000000001',
  'b1000000-0000-4000-8000-000000000002',
  'b2000000-0000-4000-8000-000000000001',
  'b3000000-0000-4000-8000-000000000001',
  'scheduled', 'requested',
  now() + interval '2 days', now() + interval '2 days 45 minutes',
  'شارع النيل 5'
)
on conflict (id) do nothing;

set role authenticated;

-- 1) قبل القبول: لا رقم
select pg_temp.act_as('b1000000-0000-4000-8000-000000000002');
select pg_temp.assert_count(0,
  $$select count(*) from public.booking_provider_contact('b4000000-0000-4000-8000-000000000001')$$,
  'قبل قبول الحجز لا يظهر رقم الممرض');

-- 2) مريض آخر: لا رقم
select pg_temp.act_as('b1000000-0000-4000-8000-000000000003');
select pg_temp.assert_count(0,
  $$select count(*) from public.booking_provider_contact('b4000000-0000-4000-8000-000000000001')$$,
  'مريض آخر لا يرى رقم الممرض');

-- 3) بعد القبول: الرقم لصاحب الحجز
reset role;
select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');
update public.bookings set status = 'confirmed'
where id = 'b4000000-0000-4000-8000-000000000001';
set role authenticated;

select pg_temp.act_as('b1000000-0000-4000-8000-000000000002');
select pg_temp.assert_count(1,
  $$select count(*) from public.booking_provider_contact('b4000000-0000-4000-8000-000000000001')
     where provider_phone = '+201000000001' and provider_name = 'ممرضة التواصل'$$,
  'بعد قبول الحجز يظهر رقم الممرض لصاحب الحجز');

select pg_temp.act_as('b1000000-0000-4000-8000-000000000003');
select pg_temp.assert_count(0,
  $$select count(*) from public.booking_provider_contact('b4000000-0000-4000-8000-000000000001')$$,
  'مريض آخر يبقى بلا رقم بعد القبول');

-- 4) بعد انتهاء الحجز: الرقم يتقفل من جديد
reset role;
select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');
update public.bookings set status = 'in_progress'
where id = 'b4000000-0000-4000-8000-000000000001';
set role authenticated;
select pg_temp.act_as('b1000000-0000-4000-8000-000000000002');
select pg_temp.assert_count(1,
  $$select count(*) from public.booking_provider_contact('b4000000-0000-4000-8000-000000000001')$$,
  'أثناء الزيارة الرقم متاح');

reset role;
select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');
update public.bookings set status = 'completed'
where id = 'b4000000-0000-4000-8000-000000000001';
set role authenticated;
select pg_temp.act_as('b1000000-0000-4000-8000-000000000002');
select pg_temp.assert_count(0,
  $$select count(*) from public.booking_provider_contact('b4000000-0000-4000-8000-000000000001')$$,
  'بعد انتهاء الحجز يتقفل الرقم');

select 'BOOKING CONTACT TESTS PASSED' as result;
