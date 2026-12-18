-- ============================================================================
-- 07 — كتالوج الصلاحيات وربطها بالأدوار
-- RLS هي التي تفرض المنع فعليًا في قاعدة البيانات. هذا الجدول يصف الصلاحيات
-- بشكل صريح لتفيد لوحة الإدارة القادمة (من يوافق على ماذا) وواجهة التطبيق.
-- المشرف العام يملك كل الصلاحيات ضمنيًا. أدوار الطاقم تُمنح مجموعة محددة.
-- آمن للتشغيل أكثر من مرة.
-- ============================================================================

create table if not exists public.permissions (
  code          text primary key check (code ~ '^[a-z_]{3,40}(\.[a-z_]{3,40})?$'),
  description_ar text not null,
  description_en text not null,
  created_at    timestamptz not null default now()
);

comment on table public.permissions is
  'كتالوج صلاحيات بأسماء ثابتة. الفرض الفعلي في سياسات RLS، وهذا للوصف والإدارة.';

create table if not exists public.role_permissions (
  role            public.user_role not null,
  permission_code text not null references public.permissions (code) on delete cascade,
  created_at      timestamptz not null default now(),
  primary key (role, permission_code)
);

insert into public.permissions (code, description_ar, description_en) values
  ('catalog.manage',        'إدارة كتالوج الخدمات والفئات',        'Manage the service catalog'),
  ('institutions.manage',   'إنشاء وإدارة المؤسسات',                'Create and manage institutions'),
  ('institutions.view',     'عرض بيانات المؤسسة',                   'View institution data'),
  ('users.view',            'عرض المستخدمين',                       'View users'),
  ('users.manage',          'إدارة المستخدمين وحالتهم',             'Manage users and their status'),
  ('providers.approve',     'اعتماد مقدّمي الخدمة وخدماتهم',        'Approve providers and their services'),
  ('credentials.verify',    'التحقق من مؤهلات الممرضين',            'Verify nurse credentials'),
  ('pricing.manage',        'إدارة الأسعار',                        'Manage pricing'),
  ('commissions.manage',    'إدارة قواعد العمولة',                  'Manage commission rules'),
  ('bookings.view_all',     'عرض كل الحجوزات',                      'View all bookings'),
  ('bookings.manage',       'إدارة الحجوزات',                       'Manage bookings'),
  ('documents.review',      'مراجعة المستندات',                     'Review documents'),
  ('complaints.manage',     'إدارة الشكاوى',                        'Manage complaints'),
  ('reviews.moderate',      'مراجعة التقييمات',                     'Moderate reviews'),
  ('reports.view',          'عرض التقارير',                         'View reports'),
  ('audit.view',            'عرض سجل التدقيق',                      'View the audit log'),
  ('notifications.send',    'إرسال إشعارات',                        'Send notifications')
on conflict (code) do nothing;

-- المشرف العام: كل الصلاحيات
insert into public.role_permissions (role, permission_code)
select 'super_admin', code from public.permissions
on conflict do nothing;

-- طاقم المؤسسة: ما يخص مؤسسته فقط (النطاق يُفرض في RLS، لا هنا)
insert into public.role_permissions (role, permission_code)
select r.role, p.code
from (values ('agency_staff'::public.user_role), ('hospital_staff'::public.user_role)) as r(role)
cross join (values
  ('institutions.view'), ('users.view'), ('providers.approve'), ('credentials.verify'),
  ('bookings.manage'), ('documents.review'), ('complaints.manage'), ('reports.view')
) as p(code)
on conflict do nothing;

alter table public.permissions enable row level security;
alter table public.role_permissions enable row level security;

-- السياسات في الملف 08 لأنها تعتمد على دوال الصلاحيات المعرّفة هناك.
