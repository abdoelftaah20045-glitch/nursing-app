-- ============================================================================
-- 50_owner_decisions_test.sql — اختبارات قرارات المالك الأربعة
-- 1) عمولة متغيرة بلا نسبة افتراضية، ولقطة ثابتة في الحجز.
-- 2) دليل مؤسسات معتمدة للمرضى مع إرسال طلب خدمة، وعزل كامل.
-- 3) منطقة عمل الممرض وخصوصية الإحداثيات.
-- 4) البحث بفلترة المنطقة.
-- يعمل على قاعدة فارغة بعد تطبيق sql/.
-- ============================================================================

create or replace function pg_temp.act_as(p_profile uuid)
returns void language sql as $$
  select set_config('request.jwt.claims',
                    json_build_object('sub', p_profile::text, 'role', 'authenticated')::text, false),
         set_config('request.jwt.claim.sub', p_profile::text, false)
$$;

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

-- ---------------------------------------------------------------------------
-- تجهيز: ممرضة معتمدة، مريض، مؤسسة معتمدة وأخرى قيد الاعتماد
-- ---------------------------------------------------------------------------
insert into auth.users (id, email, raw_user_meta_data) values
  ('e0000000-0000-4000-8000-000000000001', 'owner.e@test.local', '{"full_name":"صاحب وكالة هـ"}'),
  ('e0000000-0000-4000-8000-000000000002', 'nurse.e@test.local', '{"full_name":"ممرضة هـ","requested_role":"nurse"}'),
  ('e0000000-0000-4000-8000-000000000003', 'patient.e@test.local', '{"full_name":"مريض هـ","requested_role":"patient"}')
on conflict (id) do nothing;

insert into public.institutions (id, name, type, status, city, created_by) values
  ('e1000000-0000-4000-8000-000000000001', 'وكالة هـ', 'agency', 'active', 'الإسكندرية',
   'e0000000-0000-4000-8000-000000000001'),
  ('e1000000-0000-4000-8000-000000000002', 'مستشفى قيد الاعتماد', 'hospital', 'pending', 'القاهرة',
   'e0000000-0000-4000-8000-000000000001')
on conflict (id) do nothing;

insert into public.user_roles (profile_id, role, institution_id) values
  ('e0000000-0000-4000-8000-000000000001', 'agency_staff', 'e1000000-0000-4000-8000-000000000001')
on conflict do nothing;

-- بقية التجهيز بصلاحية المشرف العام، لأن مُشغّلات الملكية تحتاج مستخدمًا حقيقيًا.
set role authenticated;
select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');

insert into public.providers (id, kind, profile_id, institution_id, display_name, status, is_accepting_bookings) values
  ('e2000000-0000-4000-8000-000000000001', 'nurse',
   'e0000000-0000-4000-8000-000000000002',
   'e1000000-0000-4000-8000-000000000001', 'ممرضة هـ', 'approved', true)
on conflict (id) do nothing;

insert into public.nurse_profiles (provider_id, verification_status)
values ('e2000000-0000-4000-8000-000000000001', 'verified')
on conflict (provider_id) do nothing;

insert into public.nurse_service_areas (provider_id, governorate, city, neighborhoods)
values ('e2000000-0000-4000-8000-000000000001', 'الإسكندرية', 'سموحة', array['سموحة', 'سيدي جابر'])
on conflict (provider_id) do nothing;

insert into public.provider_locations (provider_id, latitude, longitude, city, consent_at, shared_at)
values ('e2000000-0000-4000-8000-000000000001', 31.2156, 29.9553, 'الإسكندرية', now(), now())
on conflict (provider_id) do nothing;

insert into public.provider_services (id, provider_id, service_id, approval_status, is_active)
values ('e3000000-0000-4000-8000-000000000001', 'e2000000-0000-4000-8000-000000000001',
        (select id from public.services where code = 'wound_dressing'), 'approved', true)
on conflict (id) do nothing;

insert into public.provider_pricing (provider_service_id, amount_minor, currency, unit)
values ('e3000000-0000-4000-8000-000000000001', 30000, 'EGP', 'visit')
on conflict do nothing;

-- القواعد القديمة من اختبارات سابقة تُغلق حتى نبدأ من "لا قاعدة".
update public.commission_rules set effective_to = now() where effective_to is null;

-- ---------------------------------------------------------------------------
-- 1) العمولة: بلا قاعدة = صفر، ثم الاتفاق الخاص يفوز
-- ---------------------------------------------------------------------------
create or replace function pg_temp.new_booking(p_id uuid)
returns void language plpgsql as $$
begin
  insert into public.bookings (
    id, patient_id, provider_id, provider_service_id, booking_type,
    scheduled_start, scheduled_end, patient_address_line
  ) values (
    p_id, 'e0000000-0000-4000-8000-000000000003',
    'e2000000-0000-4000-8000-000000000001',
    'e3000000-0000-4000-8000-000000000001',
    'scheduled', now() + interval '2 days', now() + interval '2 days 45 minutes',
    'شارع سموحة 5'
  );
end $$;

select pg_temp.act_as('e0000000-0000-4000-8000-000000000003');
select pg_temp.new_booking('e4000000-0000-4000-8000-000000000001');

select pg_temp.assert_value('0',
  $$select commission_rate_bps::text from public.bookings where id = 'e4000000-0000-4000-8000-000000000001'$$,
  'بلا قاعدة عمولة لا تُفرض أي نسبة افتراضية');
select pg_temp.assert_value('30000',
  $$select provider_net_minor::text from public.booking_financials
     where booking_id = 'e4000000-0000-4000-8000-000000000001'$$,
  'صافي الممرضة كامل السعر عندما لا توجد عمولة');

-- قاعدة منصة صريحة
select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');
insert into public.commission_rules (scope, rate_bps, currency, label)
values ('platform', 1200, 'EGP', 'قاعدة منصة تجريبية');

select pg_temp.act_as('e0000000-0000-4000-8000-000000000003');
select pg_temp.new_booking('e4000000-0000-4000-8000-000000000002');
select pg_temp.assert_value('1200',
  $$select commission_rate_bps::text from public.bookings where id = 'e4000000-0000-4000-8000-000000000002'$$,
  'قاعدة المنصة تُطبَّق عند عدم وجود أخص');

-- اتفاق خاص بمقدّم الخدمة يتجاوز قاعدة المنصة
select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');
insert into public.commission_rules (scope, provider_id, rate_bps, currency, label)
values ('platform', 'e2000000-0000-4000-8000-000000000001', 500, 'EGP', 'اتفاق خاص');

select pg_temp.act_as('e0000000-0000-4000-8000-000000000003');
select pg_temp.new_booking('e4000000-0000-4000-8000-000000000003');
select pg_temp.assert_value('500',
  $$select commission_rate_bps::text from public.bookings where id = 'e4000000-0000-4000-8000-000000000003'$$,
  'الاتفاق الخاص يتجاوز قاعدة المنصة');

-- قاعدة المؤسسة أدنى من الاتفاق الخاص
select pg_temp.act_as('e0000000-0000-4000-8000-000000000001');
insert into public.commission_rules (scope, institution_id, rate_bps, currency)
values ('institution', 'e1000000-0000-4000-8000-000000000001', 900, 'EGP');

select pg_temp.act_as('e0000000-0000-4000-8000-000000000003');
select pg_temp.new_booking('e4000000-0000-4000-8000-000000000004');
select pg_temp.assert_value('500',
  $$select commission_rate_bps::text from public.bookings where id = 'e4000000-0000-4000-8000-000000000004'$$,
  'الاتفاق الخاص أقوى من قاعدة المؤسسة');

-- إغلاق الاتفاق الخاص: تصبح قاعدة المؤسسة هي السارية
select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');
update public.commission_rules set effective_to = now()
where provider_id = 'e2000000-0000-4000-8000-000000000001' and effective_to is null;

select pg_temp.act_as('e0000000-0000-4000-8000-000000000003');
select pg_temp.new_booking('e4000000-0000-4000-8000-000000000005');
select pg_temp.assert_value('900',
  $$select commission_rate_bps::text from public.bookings where id = 'e4000000-0000-4000-8000-000000000005'$$,
  'بعد إغلاق الاتفاق الخاص تُطبَّق قاعدة المؤسسة');

-- اللقطة لا تتغيّر عند تعديل القواعد
select pg_temp.act_as('a0000000-0000-4000-8000-000000000001');
update public.commission_rules set effective_to = now() where scope = 'platform' and effective_to is null;
insert into public.commission_rules (scope, rate_bps, currency) values ('platform', 2000, 'EGP');

select pg_temp.assert_value('900',
  $$select commission_rate_bps::text from public.bookings where id = 'e4000000-0000-4000-8000-000000000005'$$,
  'عمولة حجز قديم لا تتغيّر عند تعديل القواعد');

-- ---------------------------------------------------------------------------
-- 2) الدليل: المعتمدة فقط، والطلب يصل للمؤسسة ولا يخرج عنها
-- ---------------------------------------------------------------------------
select pg_temp.act_as('e0000000-0000-4000-8000-000000000003');
select pg_temp.assert_count(0,
  $$select count(*) from public.institutions where status <> 'active'$$,
  'المريض لا يرى أي مؤسسة غير معتمدة');
select pg_temp.assert_count(0,
  $$select count(*) from public.list_institutions() d
     where d.id = 'e1000000-0000-4000-8000-000000000002'$$,
  'الدليل العام لا يعرض المؤسسة قيد الاعتماد');
select pg_temp.assert_count(1,
  $$select count(*) from public.list_institutions('وكالة هـ') d
     where d.id = 'e1000000-0000-4000-8000-000000000001'$$,
  'الدليل يعرض المؤسسة المعتمدة بالبحث بالاسم');

insert into public.institution_service_requests (institution_id, patient_profile_id, notes)
values ('e1000000-0000-4000-8000-000000000001',
        'e0000000-0000-4000-8000-000000000003', 'مطلوب تغيير ضماد في البيت');

select pg_temp.assert_count(1,
  $$select count(*) from public.institution_service_requests$$,
  'المريض يرى طلبه');

select pg_temp.act_as('e0000000-0000-4000-8000-000000000001');
select pg_temp.assert_count(1,
  $$select count(*) from public.institution_service_requests$$,
  'موظف المؤسسة يرى الطلب');

-- ---------------------------------------------------------------------------
-- 3) منطقة العمل والخصوصية
-- ---------------------------------------------------------------------------
select pg_temp.act_as('e0000000-0000-4000-8000-000000000003');
select pg_temp.assert_value('الإسكندرية',
  $$select governorate from public.nurse_service_areas
     where provider_id = 'e2000000-0000-4000-8000-000000000001'$$,
  'المريض يرى منطقة عمل الممرضة (وصف عام)');
select pg_temp.assert_count(0, $$select count(*) from public.provider_locations$$,
  'إحداثيات الممرضة لا تُقرأ لغير صاحبها');

select pg_temp.act_as('e0000000-0000-4000-8000-000000000002');
select pg_temp.assert_count(1, $$select count(*) from public.provider_locations$$,
  'الممرضة تقرأ إحداثياتها هي');

update public.nurse_service_areas
set city = 'العجمي', neighborhoods = array['العجمي', 'الهانوفيل']
where provider_id = 'e2000000-0000-4000-8000-000000000001';

select pg_temp.assert_value('العجمي',
  $$select city from public.nurse_service_areas
     where provider_id = 'e2000000-0000-4000-8000-000000000001'$$,
  'الممرضة تعدّل منطقتها');

-- ---------------------------------------------------------------------------
-- 4) البحث بفلترة المنطقة والمسافة، بلا كشف الإحداثيات
-- ---------------------------------------------------------------------------
select pg_temp.assert_count(1,
  $$select count(*) from public.search_providers(null, null, null, null, 31.2, 29.95, null, 'best', 50, 'الإسكندرية', null)$$,
  'البحث بالمحافظة يرجع الممرضة');

select pg_temp.assert_count(0,
  $$select count(*) from public.search_providers(null, null, null, null, null, null, null, 'best', 50, 'القاهرة', null)$$,
  'البحث بمحافظة أخرى لا يرجعها');

select pg_temp.assert_count(1,
  $$select count(*) from public.search_providers(null, null, null, null, null, null, null, 'best', 50)
     where area_city = 'العجمي' and distance_km is null$$,
  'البحث يعرض المدينة والمسافة دون إحداثيات');

select 'OWNER DECISIONS TESTS PASSED' as result;
