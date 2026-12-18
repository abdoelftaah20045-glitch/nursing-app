-- ============================================================================
-- 17 — سجل التغييرات (Audit log)
-- صف لكل إنشاء/تعديل/حذف على الجداول الحساسة: من فعلها، وفي أي مؤسسة،
-- وماذا كان قبلها وبعدها. السجل للقراءة فقط ولا يمكن تعديله أو حذفه.
-- يُكتب من مُشغّلات (triggers) بصلاحية داخلية، لا من التطبيق.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.audit_logs (
  id               bigint generated always as identity primary key,
  actor_profile_id uuid,
  actor_role       text,
  institution_id   uuid,
  action           text not null check (action in ('insert', 'update', 'delete')),
  entity_type      text not null,
  entity_id        uuid,
  before_data      jsonb,
  after_data       jsonb,
  created_at       timestamptz not null default now()
);

comment on table public.audit_logs is
  'سجل تدقيق غير قابل للتعديل. institution_id قد يكون فارغًا لعمليات المنصة العامة.';

create index if not exists audit_logs_created_idx on public.audit_logs (created_at desc);
create index if not exists audit_logs_institution_idx on public.audit_logs (institution_id, created_at desc);
create index if not exists audit_logs_entity_idx on public.audit_logs (entity_type, entity_id);

create or replace function app_private.audit_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_new         jsonb;
  v_old         jsonb;
  v_institution uuid;
  v_entity      uuid;
  v_action      text;
begin
  if tg_op = 'INSERT' then
    v_new := to_jsonb(new);
    v_action := 'insert';
  elsif tg_op = 'UPDATE' then
    v_new := to_jsonb(new);
    v_old := to_jsonb(old);
    v_action := 'update';
  else
    v_old := to_jsonb(old);
    v_action := 'delete';
  end if;

  v_entity := coalesce((v_new ->> 'id')::uuid, (v_old ->> 'id')::uuid);
  v_institution := coalesce(
    (v_new ->> 'institution_id')::uuid,
    (v_old ->> 'institution_id')::uuid,
    case when tg_table_name = 'institutions' then v_entity else null end
  );

  insert into public.audit_logs (
    actor_profile_id, actor_role, institution_id, action, entity_type, entity_id, before_data, after_data
  ) values (
    auth.uid(), current_user, v_institution, v_action, tg_table_name, v_entity, v_old, v_new
  );

  return null;
end;
$$;

do $$
declare
  t text;
begin
  foreach t in array array[
    'institutions', 'user_roles', 'role_permissions', 'providers', 'provider_services',
    'provider_pricing', 'commission_rules', 'bookings', 'documents',
    'patient_profiles', 'patient_addresses', 'nurse_profiles', 'nurse_credentials',
    'complaints', 'reviews'
  ] loop
    execute format('drop trigger if exists %I_audit on public.%I', t, t);
    execute format(
      'create trigger %I_audit after insert or update or delete on public.%I
         for each row execute function app_private.audit_change()', t, t);
  end loop;
end $$;

alter table public.audit_logs enable row level security;

drop policy if exists audit_logs_select on public.audit_logs;
create policy audit_logs_select on public.audit_logs
  for select to authenticated
  using (
    app_private.is_super_admin()
    or (institution_id is not null and app_private.is_staff_of(institution_id))
  );
