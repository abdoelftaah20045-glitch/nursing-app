-- ============================================================================
-- 24 — المخازن الخاصة: مستندات وصور شخصية
-- bucket باسم documents للمستندات الطبية، وbucket باسم avatars لصور الممرضين.
-- الاثنان خاصان (public = false): لا رابط عام لأي ملف، والقراءة عبر رابط موقّع
-- بعد فحص الصلاحية في قاعدة البيانات.
-- إن ظهر خطأ في إنشاء الـbucket من محرّر SQL، أنشئه من الواجهة بنفس الاسم
-- وبنفس الإعدادات (Private) ثم أعد تشغيل هذا الملف.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'documents', 'documents', false, 26214400,
  array['application/pdf', 'image/jpeg', 'image/png', 'image/heic', 'image/webp']
)
on conflict (id) do update
  set public = false,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'avatars', 'avatars', false, 5242880,
  array['image/jpeg', 'image/png', 'image/heic', 'image/webp']
)
on conflict (id) do update
  set public = false,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- ------------------------------- المستندات -------------------------------
drop policy if exists documents_objects_insert on storage.objects;
create policy documents_objects_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'documents'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists documents_objects_select on storage.objects;
create policy documents_objects_select on storage.objects
  for select to authenticated
  using (
    bucket_id = 'documents'
    and (
      (storage.foldername(name))[1] = auth.uid()::text
      or exists (
        select 1 from public.documents d
        where d.storage_bucket = storage.objects.bucket_id
          and d.storage_path = storage.objects.name
          and app_private.can_read_document(d)
      )
    )
  );

drop policy if exists documents_objects_delete on storage.objects;
create policy documents_objects_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'documents'
    and (storage.foldername(name))[1] = auth.uid()::text
    and not exists (
      select 1 from public.documents d
      where d.storage_bucket = storage.objects.bucket_id
        and d.storage_path = storage.objects.name
        and d.status <> 'pending'
    )
  );

-- ------------------------------ الصور الشخصية ------------------------------
-- كل مستخدم يرفع في مجلده فقط: <profile_id>/avatar.jpg
-- القراءة متاحة للمسجّلين لأن الصورة تظهر في بروفايل الممرض داخل التطبيق.
drop policy if exists avatars_objects_insert on storage.objects;
create policy avatars_objects_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists avatars_objects_update on storage.objects;
create policy avatars_objects_update on storage.objects
  for update to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  )
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists avatars_objects_select on storage.objects;
create policy avatars_objects_select on storage.objects
  for select to authenticated
  using (bucket_id = 'avatars');

drop policy if exists avatars_objects_delete on storage.objects;
create policy avatars_objects_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );
