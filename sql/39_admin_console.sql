-- ============================================================================
-- 39 — لوحة الأدمن: التوثيق، الحجوزات، المؤسسات، المدفوعات، الإحصائيات، الدعم
-- كل عمليات الأدمن تمر عبر دوال security definer تتحقق من super_admin أولًا،
-- وتُسجّل كل عملية إدارية في سجل تدقيق append-only (لا تعديل ولا حذف).
-- لا حذف لبيانات المستخدمين: التعليق والإغلاق فقط.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- أنواع الدعم
-- ---------------------------------------------------------------------------
do $$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'support_ticket_status' and n.nspname = 'public') then
    create type public.support_ticket_status as enum ('open', 'in_review', 'resolved', 'closed');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'support_ticket_category' and n.nspname = 'public') then
    create type public.support_ticket_category as enum (
      'booking', 'payment', 'verification', 'account', 'complaint', 'other'
    );
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- سجل تدقيق الأدمن: يُكتب من الدوال فقط، ويُقرأ للأدمن فقط.
-- ---------------------------------------------------------------------------
create table if not exists public.admin_audit_log (
  id                bigserial primary key,
  actor_profile_id  uuid references public.profiles (id) on delete set null,
  action            text not null check (char_length(action) between 1 and 80),
  target_table      text not null check (char_length(target_table) between 1 and 63),
  target_id         uuid,
  details           jsonb not null default '{}'::jsonb,
  created_at        timestamptz not null default now()
);

comment on table public.admin_audit_log is
  'سجل كل عملية إدارية: مَن، ماذا، على أي صف، ومتى. لا يُعدَّل ولا يُحذف.';

create index if not exists admin_audit_log_created_idx on public.admin_audit_log (created_at desc);
create index if not exists admin_audit_log_target_idx on public.admin_audit_log (target_table, target_id);

alter table public.admin_audit_log enable row level security;

drop policy if exists admin_audit_log_admin_read on public.admin_audit_log;
create policy admin_audit_log_admin_read on public.admin_audit_log
  for select to authenticated
  using (app_private.is_super_admin());

-- لا سياسة insert/update/delete: الكتابة من الدوال security definer فقط،
-- ولا يمكن تعديل السجل أو حذفه من أي عميل.

create or replace function app_private.log_admin_action(
  p_action text,
  p_target_table text,
  p_target_id uuid,
  p_details jsonb default '{}'::jsonb
)
returns void
language sql
security definer
set search_path = ''
as $$
  insert into public.admin_audit_log (actor_profile_id, action, target_table, target_id, details)
  values (auth.uid(), p_action, p_target_table, p_target_id, coalesce(p_details, '{}'::jsonb));
$$;

revoke all on function app_private.log_admin_action(text, text, uuid, jsonb) from public;

-- ---------------------------------------------------------------------------
-- الدعم: تذكرة + رسائل. رسالة داخلية لا يراها إلا الأدمن.
-- ---------------------------------------------------------------------------
create table if not exists public.support_tickets (
  id            uuid primary key default gen_random_uuid(),
  opened_by     uuid not null references public.profiles (id) on delete cascade,
  booking_id    uuid references public.bookings (id) on delete set null,
  category      public.support_ticket_category not null default 'other',
  subject       text not null check (char_length(subject) between 3 and 120),
  status        public.support_ticket_status not null default 'open',
  assigned_to   uuid references public.profiles (id) on delete set null,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

comment on table public.support_tickets is
  'تذاكر الدعم. الإغلاق لا يحذف التذكرة ولا رسائلها.';

create index if not exists support_tickets_opened_idx on public.support_tickets (opened_by, created_at desc);
create index if not exists support_tickets_status_idx on public.support_tickets (status, created_at desc);

create table if not exists public.support_ticket_messages (
  id                uuid primary key default gen_random_uuid(),
  ticket_id         uuid not null references public.support_tickets (id) on delete cascade,
  author_profile_id uuid not null references public.profiles (id) on delete cascade,
  body              text not null check (char_length(body) between 1 and 4000),
  is_internal       boolean not null default false,
  created_at        timestamptz not null default now()
);

comment on column public.support_ticket_messages.is_internal is
  'ملاحظة داخلية لفريق الدعم: لا تظهر لصاحب التذكرة.';

create index if not exists support_ticket_messages_ticket_idx
  on public.support_ticket_messages (ticket_id, created_at);

drop trigger if exists support_tickets_set_updated_at on public.support_tickets;
create trigger support_tickets_set_updated_at
  before update on public.support_tickets
  for each row execute function app_private.set_updated_at();

alter table public.support_tickets enable row level security;
alter table public.support_ticket_messages enable row level security;

drop policy if exists support_tickets_owner_read on public.support_tickets;
create policy support_tickets_owner_read on public.support_tickets
  for select to authenticated
  using (opened_by = auth.uid() or app_private.is_super_admin());

drop policy if exists support_tickets_owner_insert on public.support_tickets;
create policy support_tickets_owner_insert on public.support_tickets
  for insert to authenticated
  with check (opened_by = auth.uid() and status = 'open' and assigned_to is null);

drop policy if exists support_tickets_owner_close on public.support_tickets;
create policy support_tickets_owner_close on public.support_tickets
  for update to authenticated
  using (opened_by = auth.uid() or app_private.is_super_admin())
  with check (opened_by = auth.uid() or app_private.is_super_admin());

drop policy if exists support_messages_read on public.support_ticket_messages;
create policy support_messages_read on public.support_ticket_messages
  for select to authenticated
  using (
    app_private.is_super_admin()
    or (
      not is_internal
      and exists (
        select 1 from public.support_tickets t
        where t.id = ticket_id and t.opened_by = auth.uid()
      )
    )
  );

drop policy if exists support_messages_insert on public.support_ticket_messages;
create policy support_messages_insert on public.support_ticket_messages
  for insert to authenticated
  with check (
    author_profile_id = auth.uid()
    and (
      app_private.is_super_admin()
      or (
        not is_internal
        and exists (
          select 1 from public.support_tickets t
          where t.id = ticket_id and t.opened_by = auth.uid()
        )
      )
    )
  );

-- ---------------------------------------------------------------------------
-- عمليات الأدمن (كلها تتحقق من super_admin وتُسجّل في التدقيق)
-- ---------------------------------------------------------------------------
create or replace function app_private.require_super_admin()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not app_private.is_super_admin() then
    raise exception 'not authorized' using errcode = '42501';
  end if;
end $$;

revoke all on function app_private.require_super_admin() from public;

-- مراجعة مستند توثيق (قبول/رفض) — لا حذف للمستند.
create or replace function public.admin_review_document(
  p_document_id uuid,
  p_decision public.document_status,
  p_note text default null
)
returns public.documents
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_doc public.documents;
begin
  perform app_private.require_super_admin();

  if p_decision not in ('verified', 'rejected') then
    raise exception 'invalid decision' using errcode = '22023';
  end if;

  if p_decision = 'rejected' and (p_note is null or char_length(btrim(p_note)) < 3) then
    raise exception 'rejection requires a note' using errcode = '22023';
  end if;

  update public.documents d
     set status = p_decision,
         reviewed_by = auth.uid(),
         reviewed_at = now(),
         review_note = p_note
   where d.id = p_document_id
   returning * into v_doc;

  if v_doc.id is null then
    raise exception 'document not found' using errcode = 'P0002';
  end if;

  perform app_private.log_admin_action(
    'document.' || p_decision::text,
    'documents',
    v_doc.id,
    jsonb_build_object('owner_profile_id', v_doc.owner_profile_id, 'note', p_note)
  );

  return v_doc;
end $$;

revoke all on function public.admin_review_document(uuid, public.document_status, text) from public;
grant execute on function public.admin_review_document(uuid, public.document_status, text) to authenticated;

-- تغيير حالة مقدّم خدمة (اعتماد/تعليق) مع سبب إلزامي للتعليق.
create or replace function public.admin_set_provider_status(
  p_provider_id uuid,
  p_status public.provider_status,
  p_reason text default null
)
returns public.providers
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_provider public.providers;
begin
  perform app_private.require_super_admin();

  if p_status = 'suspended' and (p_reason is null or char_length(btrim(p_reason)) < 3) then
    raise exception 'suspension requires a reason' using errcode = '22023';
  end if;

  update public.providers p
     set status = p_status
   where p.id = p_provider_id
   returning * into v_provider;

  if v_provider.id is null then
    raise exception 'provider not found' using errcode = 'P0002';
  end if;

  perform app_private.log_admin_action(
    'provider.' || p_status::text,
    'providers',
    v_provider.id,
    jsonb_build_object('reason', p_reason)
  );

  return v_provider;
end $$;

revoke all on function public.admin_set_provider_status(uuid, public.provider_status, text) from public;
grant execute on function public.admin_set_provider_status(uuid, public.provider_status, text) to authenticated;

-- اعتماد مؤسسة أو تعليقها.
create or replace function public.admin_set_institution_status(
  p_institution_id uuid,
  p_status public.institution_status,
  p_reason text default null
)
returns public.institutions
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_inst public.institutions;
begin
  perform app_private.require_super_admin();

  if p_status in ('suspended', 'closed')
     and (p_reason is null or char_length(btrim(p_reason)) < 3) then
    raise exception 'suspension requires a reason' using errcode = '22023';
  end if;

  update public.institutions i
     set status = p_status
   where i.id = p_institution_id
   returning * into v_inst;

  if v_inst.id is null then
    raise exception 'institution not found' using errcode = 'P0002';
  end if;

  perform app_private.log_admin_action(
    'institution.' || p_status::text,
    'institutions',
    v_inst.id,
    jsonb_build_object('reason', p_reason)
  );

  return v_inst;
end $$;

revoke all on function public.admin_set_institution_status(uuid, public.institution_status, text) from public;
grant execute on function public.admin_set_institution_status(uuid, public.institution_status, text) to authenticated;

-- إسناد تذكرة دعم وتغيير حالتها.
create or replace function public.admin_update_ticket(
  p_ticket_id uuid,
  p_status public.support_ticket_status default null,
  p_assignee uuid default null
)
returns public.support_tickets
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ticket public.support_tickets;
begin
  perform app_private.require_super_admin();

  update public.support_tickets t
     set status = coalesce(p_status, t.status),
         assigned_to = coalesce(p_assignee, t.assigned_to)
   where t.id = p_ticket_id
   returning * into v_ticket;

  if v_ticket.id is null then
    raise exception 'ticket not found' using errcode = 'P0002';
  end if;

  perform app_private.log_admin_action(
    'ticket.updated',
    'support_tickets',
    v_ticket.id,
    jsonb_build_object('status', v_ticket.status, 'assigned_to', v_ticket.assigned_to)
  );

  return v_ticket;
end $$;

revoke all on function public.admin_update_ticket(uuid, public.support_ticket_status, uuid) from public;
grant execute on function public.admin_update_ticket(uuid, public.support_ticket_status, uuid) to authenticated;

-- ---------------------------------------------------------------------------
-- إحصائيات المنصة (قراءة للأدمن فقط، بلا أي بيانات طبية)
-- ---------------------------------------------------------------------------
create or replace view public.admin_platform_stats
with (security_invoker = true)
as
select
  (select count(*) from public.providers)                                   as providers_total,
  (select count(*) from public.providers where status = 'approved')         as providers_approved,
  (select count(*) from public.providers where status = 'pending_review')   as providers_pending,
  (select count(*) from public.providers where status = 'suspended')        as providers_suspended,
  (select count(*) from public.institutions)                                as institutions_total,
  (select count(*) from public.institutions where status = 'pending')       as institutions_pending,
  (select count(*) from public.documents where status = 'pending')          as documents_pending,
  (select count(*) from public.bookings)                                    as bookings_total,
  (select count(*) from public.bookings where status = 'completed')         as bookings_completed,
  (select count(*) from public.bookings where status in ('cancelled', 'declined', 'no_show')) as bookings_ended_early,
  (select coalesce(sum(total_minor), 0) from public.booking_financials)     as gmv_minor,
  (select coalesce(sum(commission_amount_minor + platform_fee_minor), 0)
     from public.booking_financials)                                        as platform_revenue_minor,
  (select count(*) from public.support_tickets where status in ('open', 'in_review')) as tickets_open;

comment on view public.admin_platform_stats is
  'أرقام لوحة الأدمن. security_invoker = true حتى تُطبَّق RLS الجداول على القارئ.';

grant select on public.admin_platform_stats to authenticated;

-- أداء الحجوزات اليومي لآخر 30 يومًا (للرسم البياني).
create or replace view public.admin_daily_bookings
with (security_invoker = true)
as
select
  date_trunc('day', b.created_at)::date as day,
  count(*)                              as bookings,
  count(*) filter (where b.status = 'completed') as completed,
  coalesce(sum(f.total_minor), 0)        as gmv_minor,
  coalesce(sum(f.commission_amount_minor + f.platform_fee_minor), 0) as revenue_minor
from public.bookings b
left join public.booking_financials f on f.booking_id = b.id
where b.created_at >= now() - interval '30 days'
group by 1
order by 1;

comment on view public.admin_daily_bookings is
  'حجوزات وإيراد كل يوم لآخر ٣٠ يومًا.';

grant select on public.admin_daily_bookings to authenticated;

-- ---------------------------------------------------------------------------
-- الصلاحيات: القراءة والكتابة تُمنح للدور authenticated، وRLS يحدد الصفوف.
-- سجل التدقيق: قراءة للأدمن فقط (السياسة)، ولا كتابة مباشرة أبدًا.
-- ---------------------------------------------------------------------------
grant select on public.admin_audit_log to authenticated;
grant select, insert, update on public.support_tickets to authenticated;
grant select, insert on public.support_ticket_messages to authenticated;
