-- ============================================================================
-- 36 — منطقة عمل الممرض وخصوصية الموقع (قرار المالك)
-- الممرض يحدد محافظته ومدينته والأحياء التي يغطيها، ويعدّلها لاحقًا.
-- المنطقة وصف إداري عام (لا عنوان سكن): هي ما يظهر للمرضى في البحث.
-- إحداثيات الموقع (provider_locations) تبقى خاصة: لا تُقرأ إلا من صاحبها،
-- وتُستخدم فقط داخل search_providers لحساب مسافة تقريبية.
-- مشاركة الموقع الحالي تحتاج موافقة صريحة وقت تفعيل التوفر (consent_at).
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.nurse_service_areas (
  provider_id  uuid primary key references public.providers (id) on delete cascade,
  governorate  text not null check (char_length(btrim(governorate)) between 2 and 80),
  city         text not null check (char_length(btrim(city)) between 2 and 80),
  neighborhoods text[] not null default '{}'::text[],
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

comment on table public.nurse_service_areas is
  'منطقة عمل الممرض: محافظة ومدينة وأحياء. معلومة عامة وليست عنوان سكن.';

drop trigger if exists nurse_service_areas_set_updated_at on public.nurse_service_areas;
create trigger nurse_service_areas_set_updated_at
  before update on public.nurse_service_areas
  for each row execute function app_private.set_updated_at();

alter table public.nurse_service_areas enable row level security;

drop policy if exists nurse_service_areas_select on public.nurse_service_areas;
create policy nurse_service_areas_select on public.nurse_service_areas
  for select to authenticated
  using (true);

drop policy if exists nurse_service_areas_write on public.nurse_service_areas;
create policy nurse_service_areas_write on public.nurse_service_areas
  for all to authenticated
  using (app_private.owns_provider(provider_id) or app_private.is_super_admin())
  with check (app_private.owns_provider(provider_id) or app_private.is_super_admin());

-- ---------------------------------------------------------------------------
-- خصوصية الإحداثيات: لا قراءة لأحد غير صاحب الملف
-- ---------------------------------------------------------------------------
do $$
begin
  if not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'provider_locations' and column_name = 'shared_at'
  ) then
    alter table public.provider_locations add column shared_at timestamptz;
  end if;

  if not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'provider_locations' and column_name = 'consent_at'
  ) then
    alter table public.provider_locations add column consent_at timestamptz;
  end if;
end $$;

comment on column public.provider_locations.consent_at is
  'وقت موافقة الممرض على مشاركة موقعه الحالي عند تفعيل التوفر.';

drop policy if exists provider_locations_select on public.provider_locations;
create policy provider_locations_select on public.provider_locations
  for select to authenticated
  using (app_private.owns_provider(provider_id) or app_private.is_super_admin());

grant select, insert, update, delete on public.nurse_service_areas to authenticated;

-- ---------------------------------------------------------------------------
-- البحث: يعرض المنطقة والمسافة التقريبية فقط، ولا يكشف الإحداثيات أبدًا
-- ---------------------------------------------------------------------------
-- النسخ السابقة تُحذف: النسخة الحالية لا تقبل أي إحداثيات من العميل.
drop function if exists public.search_providers(
  uuid, integer, numeric, public.service_location, double precision,
  double precision, double precision, text, integer
);
drop function if exists public.search_providers(
  uuid, integer, numeric, public.service_location, double precision,
  double precision, double precision, text, integer, text, text
);

-- البحث: المسافة تُحسب على السيرفر من إحداثيات محفوظة (موقع الممرض + عنوان
-- المريض الافتراضي)، وتُعرض كنطاق تقريبي فقط: 0-2 أو 2-5 أو 5-10 أو +10 كم.
-- لا تُقبل إحداثيات من العميل، ولا يُرجع أي رقم مسافة دقيق ولا أي إحداثيات.
create or replace function public.search_providers(
  p_service          uuid default null,
  p_max_price_minor  integer default null,
  p_min_rating       numeric default null,
  p_location         public.service_location default null,
  p_max_band         text default null,
  p_sort             text default 'best',
  p_limit            integer default 30,
  p_governorate      text default null,
  p_city             text default null
)
returns table (
  provider_id       uuid,
  display_name      text,
  headline          text,
  price_minor       integer,
  currency          text,
  rating            numeric,
  reviews_count     integer,
  distance_band     text,
  is_verified       boolean,
  has_availability  boolean,
  match_score       numeric,
  match_reasons     text[],
  area_governorate  text,
  area_city         text
)
language sql
stable
security definer
set search_path = ''
as $$
  with origin as (
    -- عنوان المريض الافتراضي، من قاعدة البيانات لا من التطبيق.
    select pa.latitude, pa.longitude
    from public.patient_addresses pa
    where pa.patient_id = auth.uid()
      and pa.is_default
      and pa.latitude is not null
      and pa.longitude is not null
    limit 1
  ), base as (
    select
      p.id as provider_id,
      p.display_name,
      p.headline,
      np.verification_status = 'verified' as is_verified,
      pr.amount_minor as price_minor,
      pr.currency,
      coalesce(r.rating, 0)::numeric as rating,
      coalesce(r.reviews_count, 0) as reviews_count,
      case
        when o.latitude is not null and loc.latitude is not null
          then app_private.distance_km(o.latitude, o.longitude, loc.latitude, loc.longitude)
        else null
      end as distance_km,
      exists (
        select 1 from public.availability_rules ar
        where ar.provider_id = p.id and ar.is_active
      ) as has_availability,
      area.governorate as area_governorate,
      area.city as area_city
    from public.providers p
    left join origin o on true
    left join public.nurse_profiles np on np.provider_id = p.id
    left join public.provider_locations loc on loc.provider_id = p.id
    left join public.nurse_service_areas area on area.provider_id = p.id
    left join lateral (
      select pp.amount_minor, pp.currency
      from public.provider_pricing pp
      join public.provider_services ps on ps.id = pp.provider_service_id
      where ps.provider_id = p.id
        and ps.is_active
        and (p_service is null or ps.service_id = p_service)
        and pp.effective_to is null
      order by pp.amount_minor
      limit 1
    ) pr on true
    left join lateral (
      select avg(rv.rating)::numeric as rating, count(*)::integer as reviews_count
      from public.reviews rv
      join public.bookings b on b.id = rv.booking_id
      where b.provider_id = p.id
    ) r on true
    where p.kind = 'nurse'
      and p.status = 'approved'
      and p.is_accepting_bookings
      and (p_service is null or pr.amount_minor is not null)
      and (p_max_price_minor is null or pr.amount_minor <= p_max_price_minor)
      and (p_min_rating is null or coalesce(r.rating, 0) >= p_min_rating)
      and (p_governorate is null or btrim(p_governorate) = '' or area.governorate = p_governorate)
      and (p_city is null or btrim(p_city) = '' or area.city = p_city)
      and (
        p_location is null
        or exists (
          select 1 from public.provider_services ps2
          join public.services s2 on s2.id = ps2.service_id
          where ps2.provider_id = p.id
            and ps2.is_active
            and (p_service is null or ps2.service_id = p_service)
            and p_location = any (s2.service_locations)
        )
      )
  ), banded as (
    select
      base.*,
      case
        when base.distance_km is null then null
        when base.distance_km <= 2 then '0-2'
        when base.distance_km <= 5 then '2-5'
        when base.distance_km <= 10 then '5-10'
        else '10+'
      end as distance_band
    from base
  ), scored as (
    select
      banded.*,
      (
        (case when banded.is_verified then 2 else 0 end)
        + (case when banded.has_availability then 1 else 0 end)
        + (case when banded.reviews_count > 0 then 1 else 0 end)
        + coalesce(banded.rating, 0) / 5
      )::numeric as score
    from banded
    where (
      p_max_band is null
      or btrim(p_max_band) = ''
      or (p_max_band = '2' and banded.distance_band = '0-2')
      or (p_max_band = '5' and banded.distance_band in ('0-2', '2-5'))
      or (p_max_band = '10' and banded.distance_band in ('0-2', '2-5', '5-10'))
    )
  )
  select
    scored.provider_id,
    scored.display_name,
    scored.headline,
    scored.price_minor,
    scored.currency,
    scored.rating,
    scored.reviews_count,
    scored.distance_band,
    scored.is_verified,
    scored.has_availability,
    scored.score as match_score,
    array_remove(array[
      case when scored.is_verified then 'verified' end,
      case when scored.has_availability then 'has_availability' end,
      case when scored.reviews_count > 0 then 'rated' end,
      case when scored.distance_band in ('0-2', '2-5') then 'nearby' end,
      case when scored.price_minor is not null then 'has_price' end,
      case when scored.area_city is not null then 'in_area' end
    ], null) as match_reasons,
    scored.area_governorate,
    scored.area_city
  from scored
  order by
    case when p_sort = 'price' then scored.price_minor end asc nulls last,
    case when p_sort = 'rating' then scored.rating end desc,
    case when p_sort = 'distance' then scored.distance_band end asc nulls last,
    scored.score desc,
    scored.reviews_count desc
  limit greatest(1, least(coalesce(p_limit, 30), 100));
$$;

comment on function public.search_providers(
  uuid, integer, numeric, public.service_location, text, text, integer, text, text
) is 'بحث الممرضين المعتمدين: السعر الحالي والتقييم ونطاق مسافة تقريبي وأسباب مطابقة.';

grant execute on function public.search_providers(
  uuid, integer, numeric, public.service_location, text, text, integer, text, text
) to authenticated;
