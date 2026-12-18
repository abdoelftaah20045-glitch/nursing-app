/// الأدوار كما تُخزَّن في قاعدة البيانات (public.user_role).
///
/// لا تُشتق أي صلاحية في التطبيق من هذا الملف: هذا مجرد اسم الدور لعرض
/// الشاشة المناسبة. الصلاحيات الفعلية تُفرض في قاعدة البيانات عبر RLS.
enum UserRole {
  patient('patient'),
  nurse('nurse'),
  agencyStaff('agency_staff'),
  hospitalStaff('hospital_staff'),
  superAdmin('super_admin');

  const UserRole(this.dbValue);

  final String dbValue;

  static UserRole? fromDb(String? value) {
    for (final role in UserRole.values) {
      if (role.dbValue == value) return role;
    }
    return null;
  }

  /// ترتيب الأولوية عند امتلاك المستخدم أكثر من دور.
  int get priority => switch (this) {
    UserRole.superAdmin => 5,
    UserRole.agencyStaff => 4,
    UserRole.hospitalStaff => 3,
    UserRole.nurse => 2,
    UserRole.patient => 1,
  };

  static UserRole? highest(Iterable<UserRole> roles) {
    UserRole? best;
    for (final role in roles) {
      if (best == null || role.priority > best.priority) best = role;
    }
    return best;
  }
}
