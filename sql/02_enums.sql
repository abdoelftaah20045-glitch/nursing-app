-- ============================================================================
-- 02 — الأنواع (enums) المستخدمة في كل الجداول
-- القيم ثابتة ومقصودة: الأدوار، أنواع المؤسسات، حالات الاعتماد، أنواع الحجز...
-- لا يمكن حذف قيمة من enum لاحقًا، لذلك القيم هنا هي الحد الأدنى المطلوب فقط.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

do $$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'user_role' and n.nspname = 'public') then
    create type public.user_role as enum ('patient', 'nurse', 'agency_staff', 'hospital_staff', 'super_admin');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'institution_type' and n.nspname = 'public') then
    create type public.institution_type as enum ('agency', 'hospital');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'institution_status' and n.nspname = 'public') then
    create type public.institution_status as enum ('pending', 'active', 'suspended', 'closed');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'provider_kind' and n.nspname = 'public') then
    create type public.provider_kind as enum ('nurse', 'institution');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'provider_status' and n.nspname = 'public') then
    create type public.provider_status as enum ('draft', 'pending_review', 'approved', 'suspended');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'approval_status' and n.nspname = 'public') then
    create type public.approval_status as enum ('pending', 'approved', 'rejected', 'suspended');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'price_unit' and n.nspname = 'public') then
    create type public.price_unit as enum ('visit', 'hour', 'shift');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'booking_type' and n.nspname = 'public') then
    create type public.booking_type as enum ('immediate', 'scheduled', 'shift', 'recurring');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'booking_status' and n.nspname = 'public') then
    create type public.booking_status as enum (
      'requested', 'confirmed', 'in_progress', 'completed', 'cancelled', 'declined', 'no_show'
    );
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'document_type' and n.nspname = 'public') then
    create type public.document_type as enum ('national_id', 'nursing_license', 'medical_report', 'prescription', 'other');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'document_status' and n.nspname = 'public') then
    create type public.document_status as enum ('pending', 'verified', 'rejected');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'commission_scope' and n.nspname = 'public') then
    create type public.commission_scope as enum ('platform', 'institution');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'locale_code' and n.nspname = 'public') then
    create type public.locale_code as enum ('ar', 'en', 'fr', 'es', 'de');
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- إضافات المرحلة 3: التحقق، المؤهلات، الإشعارات، الشكاوى، التتبع، التقييمات
-- ---------------------------------------------------------------------------
do $$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'verification_status' and n.nspname = 'public') then
    create type public.verification_status as enum ('unverified', 'pending', 'verified', 'rejected');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'qualification_kind' and n.nspname = 'public') then
    create type public.qualification_kind as enum ('license', 'degree', 'certificate', 'training');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'notification_channel' and n.nspname = 'public') then
    create type public.notification_channel as enum ('in_app', 'push', 'email');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'notification_status' and n.nspname = 'public') then
    create type public.notification_status as enum ('pending', 'sent', 'failed', 'read');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'complaint_category' and n.nspname = 'public') then
    create type public.complaint_category as enum (
      'service_quality', 'safety', 'billing', 'conduct', 'technical', 'other'
    );
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'complaint_status' and n.nspname = 'public') then
    create type public.complaint_status as enum ('open', 'in_review', 'resolved', 'closed');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'tracking_source' and n.nspname = 'public') then
    create type public.tracking_source as enum ('provider_device', 'patient_device', 'system');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'review_status' and n.nspname = 'public') then
    create type public.review_status as enum ('published', 'pending_moderation', 'hidden');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'gender' and n.nspname = 'public') then
    create type public.gender as enum ('female', 'male', 'unspecified');
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                 where t.typname = 'service_location' and n.nspname = 'public') then
    create type public.service_location as enum ('home', 'center', 'hospital');
  end if;
end $$;
