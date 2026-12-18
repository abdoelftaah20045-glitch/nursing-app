-- ============================================================================
-- 01 — الامتدادات والمخططات الأساسية
-- ينشئ مخطط app_private للدوال المساعدة الداخلية (غير مكشوف للـ API).
-- ملاحظة: لا نحتاج أي امتداد إضافي. توليد المعرفات يستخدم gen_random_uuid()
-- وهي داخل PostgreSQL نفسه منذ الإصدار 13 (سوبابيز يشغّل 15 أو أحدث).
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create schema if not exists app_private;

revoke all on schema app_private from public;
grant usage on schema app_private to authenticated, service_role;

comment on schema app_private is
  'دوال مساعدة داخلية للصلاحيات (RLS). لا تُكشف عبر الـ API.';
