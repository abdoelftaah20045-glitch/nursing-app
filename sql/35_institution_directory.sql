-- ============================================================================
-- 35 — دليل المؤسسات العام (قرار المالك)
-- المؤسسات المعتمدة (status = 'active') تظهر لكل مستخدم مسجّل ليتصفحها ويبحث فيها
-- ويرسل لها طلب خدمة. المؤسسات غير المعتمدة تبقى مرئية لأعضائها والمشرف العام فقط.
-- العزل بين المؤسسات لا يتغيّر: الظاهر هو الاسم والمدينة وعدد الفروع والممرضين.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

drop policy if exists institutions_select on public.institutions;
create policy institutions_select on public.institutions
  for select to authenticated
  using (
    app_private.is_super_admin()
    or app_private.is_member_of(id)
    or status = 'active'
  );

-- بحث في الدليل: أعمدة عامة فقط، والمعتمدة فقط.
create or replace function public.list_institutions(
  p_search text default null,
  p_type   public.institution_type default null,
  p_limit  integer default 50
)
returns table (
  id             uuid,
  name           text,
  type           public.institution_type,
  city           text,
  address_line   text,
  branches_count integer,
  nurses_count   integer,
  services_count integer
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    i.id,
    i.name,
    i.type,
    i.city,
    i.address_line,
    (select count(*)::integer from public.institution_branches b
      where b.institution_id = i.id and b.is_active),
    (select count(*)::integer from public.institution_nurses n
      where n.institution_id = i.id and n.is_active),
    (select count(*)::integer
       from public.provider_services ps
       join public.providers p on p.id = ps.provider_id
      where p.institution_id = i.id and ps.is_active)
  from public.institutions i
  where i.status = 'active'
    and (p_type is null or i.type = p_type)
    and (
      p_search is null
      or btrim(p_search) = ''
      or i.name ilike '%' || btrim(p_search) || '%'
      or coalesce(i.city, '') ilike '%' || btrim(p_search) || '%'
    )
  order by i.name
  limit greatest(1, least(coalesce(p_limit, 50), 100));
$$;

comment on function public.list_institutions is
  'دليل المؤسسات المعتمدة للمرضى: اسم ومدينة وأعداد فقط، بلا بيانات داخلية.';

grant execute on function public.list_institutions(text, public.institution_type, integer) to authenticated;
