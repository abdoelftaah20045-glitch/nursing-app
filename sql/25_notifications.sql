-- ============================================================================
-- 25 — سجلات الإشعارات
-- صف لكل إشعار يُرسل (داخل التطبيق، أو Push لاحقًا).
-- لا نص طبي حر هنا: يُخزَّن مفتاح ترجمة (title_key) ومعاملات (body_params)،
-- فيُبنى النص في التطبيق بلغة المستخدم، ولا يظهر أي تفصيل طبي في إشعار Push.
-- الكتابة من الخادم فقط (service_role)؛ المستخدم يقرأ ويعلّم كمقروء.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.notifications (
  id           uuid primary key default gen_random_uuid(),
  profile_id   uuid not null references public.profiles (id) on delete cascade,
  channel      public.notification_channel not null default 'in_app',
  status       public.notification_status not null default 'pending',
  category     text not null check (category ~ '^[a-z_]{3,40}(\.[a-z_]{3,40})?$'),
  title_key    text not null check (title_key ~ '^[a-z][a-zA-Z0-9]{2,60}$'),
  body_params  jsonb not null default '{}'::jsonb,
  booking_id   uuid references public.bookings (id) on delete cascade,
  entity_type  text,
  entity_id    uuid,
  sent_at      timestamptz,
  read_at      timestamptz,
  created_at   timestamptz not null default now()
);

create index if not exists notifications_profile_idx on public.notifications (profile_id, created_at desc);
create index if not exists notifications_unread_idx
  on public.notifications (profile_id) where read_at is null;

comment on table public.notifications is
  'إشعارات بلا نص طبي حر: مفتاح ترجمة + معاملات. تُكتب من الخادم، ويقرأها صاحبها.';

alter table public.notifications enable row level security;

drop policy if exists notifications_select on public.notifications;
create policy notifications_select on public.notifications
  for select to authenticated
  using (profile_id = auth.uid() or app_private.is_super_admin());

-- الإرسال: الخادم (service_role) أو من يملك صلاحية الإرسال في لوحة الإدارة
drop policy if exists notifications_insert on public.notifications;
create policy notifications_insert on public.notifications
  for insert to authenticated
  with check (app_private.has_permission('notifications.send'));

drop policy if exists notifications_update_own on public.notifications;
create policy notifications_update_own on public.notifications
  for update to authenticated
  using (profile_id = auth.uid())
  with check (profile_id = auth.uid());

-- المستخدم يعلّم الإشعار كمقروء فقط، ولا يغيّر محتواه أو حالته.
create or replace function app_private.guard_notification_update()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if app_private.is_super_admin() then
    return new;
  end if;
  if new.profile_id <> old.profile_id
     or new.channel <> old.channel
     or new.category <> old.category
     or new.title_key <> old.title_key
     or new.body_params is distinct from old.body_params
     or new.status <> old.status
     or new.booking_id is distinct from old.booking_id then
    raise exception 'يمكن تعليم الإشعار كمقروء فقط' using errcode = '42501';
  end if;
  return new;
end;
$$;

drop trigger if exists notifications_guard_update on public.notifications;
create trigger notifications_guard_update
  before update on public.notifications
  for each row execute function app_private.guard_notification_update();
