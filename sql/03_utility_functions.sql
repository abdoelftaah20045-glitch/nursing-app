-- ============================================================================
-- 03 — دوال مساعدة عامة
-- set_updated_at: تحديث عمود updated_at تلقائيًا عند أي تعديل.
-- current_profile_id: رقم المستخدم الحالي كما يصل من Supabase Auth.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create or replace function app_private.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create or replace function app_private.current_profile_id()
returns uuid
language sql
stable
as $$
  select auth.uid()
$$;

comment on function app_private.current_profile_id() is
  'معرّف المستخدم الحالي من توكن Supabase. NULL إذا لم يكن الطلب مسجّل الدخول.';
