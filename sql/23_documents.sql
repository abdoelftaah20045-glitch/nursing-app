-- ============================================================================
-- 15 — المستندات الطبية
-- كل ملف يُرفع إلى مخزن خاص (bucket = documents)، ولا يُخزَّن هنا إلا مساره.
-- المسار يبدأ دائمًا بمعرّف صاحبه: <owner_profile_id>/<file>، وهذا ما تعتمد عليه
-- سياسات التخزين. لا يوجد رابط عام لأي ملف؛ القراءة بروابط موقّعة قصيرة العمر.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.documents (
  id                uuid primary key default gen_random_uuid(),
  owner_profile_id  uuid not null references public.profiles (id) on delete cascade,
  institution_id    uuid references public.institutions (id) on delete set null,
  booking_id        uuid references public.bookings (id) on delete set null,
  document_type     public.document_type not null,
  storage_bucket    text not null default 'documents' check (storage_bucket = 'documents'),
  storage_path      text not null check (storage_path ~ '^[0-9a-f-]{36}/[A-Za-z0-9._-]{1,120}$'),
  mime_type         text not null check (mime_type in (
                      'application/pdf', 'image/jpeg', 'image/png', 'image/heic', 'image/webp'
                    )),
  byte_size         bigint not null check (byte_size between 1 and 26214400),
  status            public.document_status not null default 'pending',
  reviewed_by       uuid references public.profiles (id) on delete set null,
  reviewed_at       timestamptz,
  review_note       text check (review_note is null or char_length(review_note) <= 500),
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),
  unique (storage_bucket, storage_path)
);

comment on table public.documents is
  'بيانات المستندات فقط. الملف نفسه في bucket خاص، والوصول عبر رابط موقّع بعد فحص RLS.';

create index if not exists documents_owner_idx on public.documents (owner_profile_id, created_at desc);
create index if not exists documents_institution_idx on public.documents (institution_id) where institution_id is not null;
create index if not exists documents_booking_idx on public.documents (booking_id) where booking_id is not null;

drop trigger if exists documents_set_updated_at on public.documents;
create trigger documents_set_updated_at
  before update on public.documents
  for each row execute function app_private.set_updated_at();

-- من يقرأ مستندًا؟ صاحبه، أو موظف المؤسسة التابع لها، أو الطرف المعالج في الحجز،
-- أو المشرف العام.
create or replace function app_private.can_read_document(p_document public.documents)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    p_document.owner_profile_id = auth.uid()
    or app_private.is_super_admin()
    or (p_document.institution_id is not null and app_private.is_staff_of(p_document.institution_id))
    or (
      p_document.booking_id is not null
      and exists (
        select 1 from public.bookings b
        where b.id = p_document.booking_id
          and app_private.can_manage_provider(b.provider_id)
      )
    )
$$;

create or replace function app_private.can_review_document(p_institution uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select app_private.is_super_admin()
    or (p_institution is not null and app_private.is_staff_of(p_institution))
$$;

grant execute on function
  app_private.can_read_document(public.documents),
  app_private.can_review_document(uuid)
to authenticated, service_role;

-- ---------------------------------------------------------------------------
-- تجهيز المستند وحمايته
-- ---------------------------------------------------------------------------
create or replace function app_private.prepare_document()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_booking public.bookings%rowtype;
begin
  if new.storage_path not like new.owner_profile_id::text || '/%' then
    raise exception 'مسار الملف يجب أن يبدأ بمعرّف صاحبه' using errcode = '23514';
  end if;

  if new.booking_id is not null then
    select * into v_booking from public.bookings b where b.id = new.booking_id;
    if not found then
      raise exception 'الحجز غير موجود' using errcode = '23503';
    end if;
    if v_booking.patient_id <> new.owner_profile_id
       and not app_private.can_manage_provider(v_booking.provider_id) then
      raise exception 'لا يمكنك إرفاق مستند بحجز لست طرفًا فيه' using errcode = '42501';
    end if;
    new.institution_id := v_booking.institution_id;
  end if;

  if tg_op = 'INSERT' then
    if not app_private.can_review_document(new.institution_id) then
      new.status := 'pending';
      new.reviewed_by := null;
      new.reviewed_at := null;
      new.review_note := null;
    end if;
    return new;
  end if;

  if (new.status <> old.status
      or new.reviewed_by is distinct from old.reviewed_by
      or new.review_note is distinct from old.review_note)
     and not app_private.can_review_document(old.institution_id) then
    raise exception 'مراجعة المستند تحتاج صلاحية المراجع' using errcode = '42501';
  end if;

  if new.owner_profile_id <> old.owner_profile_id
     or new.storage_path <> old.storage_path
     or new.storage_bucket <> old.storage_bucket then
    raise exception 'لا يمكن نقل المستند أو تغيير صاحبه' using errcode = '42501';
  end if;

  if new.status <> old.status then
    new.reviewed_at := now();
    new.reviewed_by := auth.uid();
  end if;

  return new;
end;
$$;

drop trigger if exists documents_guard on public.documents;
create trigger documents_guard
  before insert or update on public.documents
  for each row execute function app_private.prepare_document();

alter table public.documents enable row level security;

drop policy if exists documents_select on public.documents;
create policy documents_select on public.documents
  for select to authenticated
  using (app_private.can_read_document(documents));

drop policy if exists documents_insert on public.documents;
create policy documents_insert on public.documents
  for insert to authenticated
  with check (owner_profile_id = auth.uid());

drop policy if exists documents_update on public.documents;
create policy documents_update on public.documents
  for update to authenticated
  using (app_private.can_review_document(institution_id))
  with check (app_private.can_review_document(institution_id));

drop policy if exists documents_delete on public.documents;
create policy documents_delete on public.documents
  for delete to authenticated
  using (owner_profile_id = auth.uid() and status = 'pending');

-- ---------------------------------------------------------------------------
-- ربط المؤهلات بالمستندات (المفتاح الأجنبي بعد إنشاء الجدولين)
-- ---------------------------------------------------------------------------
do $$
begin
  if not exists (select 1 from pg_constraint where conname = 'nurse_credentials_document_fk') then
    alter table public.nurse_credentials
      add constraint nurse_credentials_document_fk
      foreign key (document_id) references public.documents (id) on delete set null;
  end if;
end $$;
