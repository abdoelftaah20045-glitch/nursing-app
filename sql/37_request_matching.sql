-- ============================================================================
-- 37 — المطابقة التلقائية: اقتراح ممرض لطلب خدمة مؤسسة
-- المؤسسة تفتح الطلب، والنظام يرتّب ممرضيها المناسبين له. الترتيب اقتراح فقط:
-- لا يُسند شيئًا من تلقاء نفسه، والإسناد يبقى قرار موظف المؤسسة.
-- كل الحساب على السيرفر: لا تُقبل من العميل إحداثيات ولا أوزان ولا ترتيب.
-- المسافة تظهر كنطاق تقريبي فقط، ولا يُرجع أي إحداثيات ولا أي رقم مسافة دقيق.
-- الاقتراح لا يخرج عن ممرضي المؤسسة النشطين المعتمدين المستعدين للحجز.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create or replace function public.suggest_nurses_for_request(
  p_request_id uuid,
  p_limit      integer default 10
)
returns table (
  provider_id      uuid,
  display_name     text,
  price_minor      integer,
  currency         text,
  rating           numeric,
  distance_band    text,
  is_verified      boolean,
  has_availability boolean,
  match_score      numeric,
  match_reasons    text[],
  area_governorate text,
  area_city        text
)
language sql
stable
security definer
set search_path = ''
as $$
  with req as (
    -- الطلب لا يُقرأ إلا لموظف المؤسسة صاحبة الطلب (أو المشرف العام).
    select r.id, r.institution_id, r.service_id, r.patient_profile_id, r.preferred_at
    from public.institution_service_requests r
    where r.id = p_request_id
      and (
        app_private.is_staff_of(r.institution_id)
        or app_private.is_super_admin()
      )
  ), origin as (
    -- أصل المسافة: عنوان المريض الافتراضي المحفوظ. لا يأتي من التطبيق.
    select pa.latitude, pa.longitude
    from public.patient_addresses pa
    where pa.patient_id = (select patient_profile_id from req)
      and pa.is_default
      and pa.latitude is not null
      and pa.longitude is not null
    limit 1
  ), base as (
    select
      p.id as provider_id,
      p.display_name,
      np.verification_status = 'verified' as is_verified,
      pr.amount_minor,
      pr.currency,
      coalesce(rv.rating, 0)::numeric as rating,
      case
        when o.latitude is not null and loc.latitude is not null
          then app_private.distance_km(o.latitude, o.longitude, loc.latitude, loc.longitude)
        else null
      end as distance_km,
      exists (
        select 1 from public.availability_rules ar
        where ar.provider_id = p.id and ar.is_active
      ) as has_availability,
      case
        when (select preferred_at from req) is null then false
        else exists (
          select 1 from public.bookings b
          where b.provider_id = p.id
            and b.status in ('confirmed', 'in_progress')
            and b.scheduled_start < (select preferred_at from req) + interval '1 hour'
            and b.scheduled_end > (select preferred_at from req)
        )
      end as has_conflict,
      area.governorate as area_governorate,
      area.city as area_city
    from public.providers p
    join public.institution_nurses inu on inu.provider_id = p.id
    left join public.nurse_profiles np on np.provider_id = p.id
    left join public.provider_locations loc on loc.provider_id = p.id
    left join public.nurse_service_areas area on area.provider_id = p.id
    left join origin o on true
    left join lateral (
      select pp.amount_minor, pp.currency
      from public.provider_pricing pp
      join public.provider_services ps on ps.id = pp.provider_service_id
      where ps.provider_id = p.id
        and ps.is_active
        and ps.approval_status = 'approved'
        and (
          (select service_id from req) is null
          or ps.service_id = (select service_id from req)
        )
        and pp.effective_to is null
      order by pp.amount_minor
      limit 1
    ) pr on true
    left join lateral (
      select avg(r.rating)::numeric as rating
      from public.reviews r
      join public.bookings b on b.id = r.booking_id
      where b.provider_id = p.id
    ) rv on true
    where inu.institution_id = (select institution_id from req)
      and inu.is_active
      and p.kind = 'nurse'
      and p.status = 'approved'
      and p.is_accepting_bookings
      and ((select service_id from req) is null or pr.amount_minor is not null)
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
        + coalesce(banded.rating, 0) / 5
        + (case when banded.distance_band in ('0-2', '2-5') then 0.5 else 0 end)
      )::numeric as score
    from banded
    -- من عنده حجز متعارض مع الوقت المطلوب لا يُقترح: الاقتراح يجب أن يكون قابلًا للحجز.
    where not banded.has_conflict
  )
  select
    scored.provider_id,
    scored.display_name,
    scored.amount_minor,
    scored.currency,
    scored.rating,
    scored.distance_band,
    scored.is_verified,
    scored.has_availability,
    scored.score as match_score,
    array_remove(array[
      case when scored.is_verified then 'verified' end,
      case when scored.has_availability then 'has_availability' end,
      case when scored.rating > 0 then 'rated' end,
      case when scored.distance_band in ('0-2', '2-5') then 'nearby' end,
      case when scored.amount_minor is not null then 'has_price' end,
      case when scored.area_city is not null then 'in_area' end
    ], null) as match_reasons,
    scored.area_governorate,
    scored.area_city
  from scored
  order by
    scored.score desc,
    scored.rating desc,
    scored.amount_minor asc nulls last,
    scored.display_name
  limit greatest(1, least(coalesce(p_limit, 10), 50));
$$;

comment on function public.suggest_nurses_for_request(uuid, integer) is
  'ترتيب ممرضي المؤسسة المناسبين لطلب خدمة: اعتماد وتوفر وتقييم ونطاق مسافة تقريبي. اقتراح فقط، والإسناد قرار الموظف.';

grant execute on function public.suggest_nurses_for_request(uuid, integer) to authenticated;
