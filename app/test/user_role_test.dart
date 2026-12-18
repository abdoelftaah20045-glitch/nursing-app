import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/data/models/user_role.dart';

void main() {
  group('UserRole', () {
    test('يقرأ قيم قاعدة البيانات', () {
      expect(UserRole.fromDb('patient'), UserRole.patient);
      expect(UserRole.fromDb('agency_staff'), UserRole.agencyStaff);
      expect(UserRole.fromDb('hospital_staff'), UserRole.hospitalStaff);
      expect(UserRole.fromDb('super_admin'), UserRole.superAdmin);
      expect(UserRole.fromDb('nurse'), UserRole.nurse);
    });

    test('يعيد null لدور غير معروف', () {
      expect(UserRole.fromDb('pharmacist'), isNull);
      expect(UserRole.fromDb(null), isNull);
    });

    test('الأولوية: المشرف ثم الطاقم ثم الممرض ثم المريض', () {
      expect(
        UserRole.highest([UserRole.patient, UserRole.nurse]),
        UserRole.nurse,
      );
      expect(
        UserRole.highest([UserRole.nurse, UserRole.hospitalStaff]),
        UserRole.hospitalStaff,
      );
      expect(
        UserRole.highest([UserRole.agencyStaff, UserRole.superAdmin]),
        UserRole.superAdmin,
      );
      expect(UserRole.highest(const []), isNull);
    });
  });
}
