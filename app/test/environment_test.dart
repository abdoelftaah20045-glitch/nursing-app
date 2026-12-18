import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/core/config/app_environment.dart';

void main() {
  group('AppFlavor', () {
    test('القيم المعروفة', () {
      expect(AppFlavor.fromValue('production'), AppFlavor.production);
      expect(AppFlavor.fromValue('staging'), AppFlavor.staging);
    });

    test('أي قيمة أخرى تعني التطوير', () {
      expect(AppFlavor.fromValue(null), AppFlavor.development);
      expect(AppFlavor.fromValue('qa'), AppFlavor.development);
    });
  });

  group('AppEnvironment', () {
    test('بلا عنوان خادم مقبول في مرحلة الأساس', () {
      final env = AppEnvironment.fromValues(flavor: 'development');
      expect(env.hasApiBaseUrl, isFalse);
      expect(env.isValid, isTrue);
      expect(env.validationError, isNull);
    });

    test('عنوان غير https مرفوض', () {
      final env = AppEnvironment.fromValues(
        flavor: 'production',
        apiBaseUrl: 'http://api.example.com',
      );
      expect(env.isValid, isFalse);
      expect(env.validationError, contains('https'));
    });

    test('عنوان https مقبول', () {
      final env = AppEnvironment.fromValues(
        flavor: 'production',
        apiBaseUrl: 'https://api.example.com',
      );
      expect(env.isValid, isTrue);
    });

    test('لا يطبع أي سرّ', () {
      final env = AppEnvironment.fromValues(
        flavor: 'production',
        apiBaseUrl: 'https://api.example.com',
      );
      expect(env.toString(), isNot(contains('key')));
      expect(env.toString(), contains('production'));
    });
  });
}
