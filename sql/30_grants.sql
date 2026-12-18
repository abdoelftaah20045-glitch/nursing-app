-- ============================================================================
-- 19 — صلاحيات الوصول (GRANT)
-- RLS وحدها لا تكفي: الدور يجب أن يملك GRANT على الجدول أصلًا.
-- anon (غير المسجّل) لا يملك أي وصول لأي جدول.
-- authenticated يملك الوصول، ثم تُصفّيه سياسات RLS.
-- سجل التدقيق: قراءة فقط، لا تعديل ولا حذف لأحد.
-- أعِد تشغيل هذا الملف بعد إضافة جداول جديدة في مرحلة لاحقة.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

revoke all on all tables in schema public from anon;

grant select, insert, update, delete on all tables in schema public to authenticated;
grant usage, select on all sequences in schema public to authenticated;

-- سجل التدقيق للقراءة فقط.
revoke insert, update, delete on public.audit_logs from authenticated;
grant select on public.audit_logs to authenticated;

-- service_role يُستخدم من الخادم فقط ولا يخضع لـ RLS.
grant all on all tables in schema public to service_role;
grant all on all sequences in schema public to service_role;

grant execute on all functions in schema app_private to authenticated, service_role;
