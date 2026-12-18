-- ============================================================================
-- 33 — البحث والمطابقة (المرحلة 10)
-- provider_locations: موقع تقديم الخدمة لكل ممرض (يستخدمه البحث بالمسافة).
-- search_providers: دالة واحدة تُرجع الممرضين المتاحين لخدمة معينة مع السعر
-- الحالي والتقييم وعدد المراجعات والمسافة وأسباب المطابقة.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.provider_locations (
  provider_id uuid primary key references public.providers (id) on delete cascade,
  latitude    double precision not null check (latitude between -90 and 90),
  longitude   double precision not null check (longitude between -180 and 180),
  city        text check (city is null or char_length(city) <= 80),
  updated_at  timestamptz not null default now()
);

comment on table public.provider_locations is
  'موقع مقدّم الخدمة لتقدير المسافة في البحث. يُحدَّث من التطبيق لاحقًا عبر خريطة.';

alter table public.provider_locations enable row level security;

drop policy if exists provider_locations_select on public.provider_locations;
create policy provider_locations_select on public.provider_locations
  for select to authenticated
  using (true);

drop policy if exists provider_locations_write on public.provider_locations;
create policy provider_locations_write on public.provider_locations
  for all to authenticated
  using (app_private.owns_provider(provider_id) or app_private.is_super_admin())
  with check (app_private.owns_provider(provider_id) or app_private.is_super_admin());

-- مسافة تقريبية بالكيلومترات بين نقطتين (haversine).
create or replace function app_private.distance_km(
  p_lat1 double precision,
  p_lon1 double precision,
  p_lat2 double precision,
  p_lon2 double precision
)
returns double precision
language sql
immutable
as $$
  select 6371 * 2 * asin(
    sqrt(
      power(sin(radians(p_lat2 - p_lat1) / 2), 2)
      + cos(radians(p_lat1)) * cos(radians(p_lat2))
        * power(sin(radians(p_lon2 - p_lon1) / 2), 2)
    )
  )
$$;

create or replace function public.search_providers(
  p_service          uuid default null,
  p_max_price_minor  integer default null,
  p_min_rating       numeric default null,
  p_location         public.service_location default null,
  p_lat              double precision default null,
  p_lon              double precision default null,
  p_max_distance_km  double precision default null,
  p_sort             text default 'best',
  p_limit            integer default 30
)
returns table (
  provider_id       uuid,
  display_name      text,
  headline          text,
  price_minor       integer,
  currency          text,
  rating            numeric,
  reviews_count     integer,
  distance_km       double precision,
  is_verified       boolean,
  has_availability  boolean,
  match_score       numeric,
  match_reasons     text[]
)
language sql
stable
security definer
set search_path = ''
as $$
  with base as (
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
        when p_lat is not null and p_lon is not null and loc.latitude is not null
          then app_private.distance_km(p_lat, p_lon, loc.latitude, loc.longitude)
        else null
      end as distance_km,
      exists (
        select 1 from public.availability_rules ar
        where ar.provider_id = p.id and ar.is_active
      ) as has_availability
    from public.providers p
    left join public.nurse_profiles np on np.provider_id = p.id
    left join public.provider_locations loc on loc.provider_id = p.id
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
  ), scored as (
    select
      base.*,
      (
        (case when base.is_verified then 2 else 0 end)
        + (case when base.has_availability then 1 else 0 end)
        + (case when base.reviews_count > 0 then 1 else 0 end)
        + coalesce(base.rating, 0) / 5
      )::numeric as score
    from base
    where (p_max_distance_km is null or base.distance_km is null
           or base.distance_km <= p_max_distance_km)
  )
  select
    scored.provider_id,
    scored.display_name,
    scored.headline,
    scored.price_minor,
    scored.currency,
    scored.rating,
    scored.reviews_count,
    scored.distance_km,
    scored.is_verified,
    scored.has_availability,
    scored.score as match_score,
    array_remove(array[
      case when scored.is_verified then 'verified' end,
      case when scored.has_availability then 'has_availability' end,
      case when scored.reviews_count > 0 then 'rated' end,
      case when scored.distance_km is not null and scored.distance_km <= 5 then 'nearby' end,
      case when scored.price_minor is not null then 'has_price' end
    ], null) as match_reasons
  from scored
  order by
    case when p_sort = 'price' then scored.price_minor end asc nulls last,
    case when p_sort = 'rating' then scored.rating end desc,
    case when p_sort = 'distance' then scored.distance_km end asc nulls last,
    scored.score desc,
    scored.reviews_count desc
  limit greatest(1, least(coalesce(p_limit, 30), 100));
$$;

comment on function public.search_providers is
  'بحث الممرضين المعتمدين مع السعر الحالي والتقييم والمسافة وأسباب المطابقة.';

grant select on public.provider_locations to authenticated;
grant execute on function public.search_providers(
  uuid, integer, numeric, public.service_location, double precision,
  double precision, double precision, text, integer
) to authenticated;
