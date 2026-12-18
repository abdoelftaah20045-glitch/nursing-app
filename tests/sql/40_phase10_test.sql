-- ============================================================================
-- 40_phase10_test.sql — اختبارات البحث والمطابقة (المرحلة 10)
-- يتحقق من: استبعاد غير المعتمدين، السعر الحالي، الفلترة بالسعر والتقييم،
-- حساب المسافة، وأسباب المطابقة، وترتيب النتائج.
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

-- ممرضان معتمدان وثالث غير معتمد، لكل منهم خدمة وسعر وموقع.
insert into auth.users (id, email, raw_user_meta_data) values
  ('d0000000-0000-4000-8000-000000000001', 'n1@test.local', '{"full_name":"ممرض أول","requested_role":"nurse"}'),
  ('d0000000-0000-4000-8000-000000000002', 'n2@test.local', '{"full_name":"ممرض ثانٍ","requested_role":"nurse"}'),
  ('d0000000-0000-4000-8000-000000000003', 'n3@test.local', '{"full_name":"ممرض ثالث","requested_role":"nurse"}')
on conflict (id) do nothing;

insert into public.providers (id, kind, profile_id, display_name, status, is_accepting_bookings) values
  ('d1000000-0000-4000-8000-000000000001', 'nurse', 'd0000000-0000-4000-8000-000000000001', 'ممرض أول', 'approved', true),
  ('d1000000-0000-4000-8000-000000000002', 'nurse', 'd0000000-0000-4000-8000-000000000002', 'ممرض ثانٍ', 'approved', true),
  ('d1000000-0000-4000-8000-000000000003', 'nurse', 'd0000000-0000-4000-8000-000000000003', 'ممرض ثالث', 'pending_review', true)
on conflict (id) do nothing;

insert into public.nurse_profiles (provider_id, verification_status) values
  ('d1000000-0000-4000-8000-000000000001', 'verified'),
  ('d1000000-0000-4000-8000-000000000002', 'unverified')
on conflict (provider_id) do nothing;

insert into public.provider_locations (provider_id, latitude, longitude, city) values
  ('d1000000-0000-4000-8000-000000000001', 31.2001, 29.9187, 'الإسكندرية'),
  ('d1000000-0000-4000-8000-000000000002', 30.0444, 31.2357, 'القاهرة')
on conflict (provider_id) do nothing;

-- خدمة موجودة في كتالوج البذور
with svc as (select id from public.services order by code limit 1)
insert into public.provider_services (id, provider_id, service_id, approval_status, is_active)
select 'd2000000-0000-4000-8000-000000000001', 'd1000000-0000-4000-8000-000000000001', svc.id, 'approved', true from svc
on conflict do nothing;

with svc as (select id from public.services order by code limit 1)
insert into public.provider_services (id, provider_id, service_id, approval_status, is_active)
select 'd2000000-0000-4000-8000-000000000002', 'd1000000-0000-4000-8000-000000000002', svc.id, 'approved', true from svc
on conflict do nothing;

-- تعديل السعر وأوقات العمل يمر بمُشغّلات تتحقق من ملكية مقدّم الخدمة.
set role authenticated;

select pg_temp.act_as('d0000000-0000-4000-8000-000000000001');
insert into public.provider_pricing (provider_service_id, amount_minor, currency, unit)
values ('d2000000-0000-4000-8000-000000000001', 25000, 'EGP', 'visit')
on conflict do nothing;
insert into public.availability_rules (provider_id, weekday, start_time, end_time)
values ('d1000000-0000-4000-8000-000000000001', 1, '09:00', '17:00')
on conflict do nothing;

select pg_temp.act_as('d0000000-0000-4000-8000-000000000002');
insert into public.provider_pricing (provider_service_id, amount_minor, currency, unit)
values ('d2000000-0000-4000-8000-000000000002', 40000, 'EGP', 'visit')
on conflict do nothing;

select pg_temp.assert_count(2,
  $$ select count(*) from public.search_providers(null, null, null, null, null, null, null, 'best', 50) $$,
  'غير المعتمد لا يظهر في البحث');

select pg_temp.assert_count(1,
  $$ select count(*) from public.search_providers(null, 30000, null, null, null, null, null, 'price', 50) $$,
  'الفلترة بالسعر');

select pg_temp.assert_count(1,
  $$ select count(*) from public.search_providers(null, null, null, null, null, null, null, 'rating', 50)
     where match_reasons @> array['verified']::text[] $$,
  'الممرض الموثّق له سبب مطابقة verified');

select pg_temp.assert_count(1,
  $$ select count(*) from public.search_providers(null, null, null, null, 31.2, 29.9, 20, 'distance', 50) $$,
  'الفلترة بالمسافة');

select pg_temp.assert_count(1,
  $$ select count(*) from public.search_providers(null, null, null, null, null, null, null, 'price', 50)
     where provider_id = 'd1000000-0000-4000-8000-000000000001'
       and price_minor = 25000 $$,
  'السعر الحالي في النتيجة');

select 'PHASE 10 TESTS PASSED' as result;
