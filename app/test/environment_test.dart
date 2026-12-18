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
    test('بلا إعدادات Supabase: غير صالح ويشرح السبب', () {
      const env = AppEnvironment(flavor: AppFlavor.development);
      expect(env.hasSupabase, isFalse);
      expect(env.isValid, isFalse);
      expect(env.validationError, contains('SUPABASE_URL'));
    });

    test('رابط بلا مفتاح مرفوض', () {
      final env = AppEnvironment.fromValues(
        flavor: 'production',
        supabaseUrl: 'https://project.supabase.co',
      );
      expect(env.isValid, isFalse);
      expect(env.validationError, contains('SUPABASE_ANON_KEY'));
    });

    test('رابط غير https مرفوض', () {
      final env = AppEnvironment.fromValues(
        flavor: 'production',
        supabaseUrl: 'http://project.supabase.co',
        supabaseAnonKey: 'abcdefghijklmnopqrstuvwx',
      );
      expect(env.isValid, isFalse);
      expect(env.validationError, contains('https'));
    });

    test('مفتاح قصير مرفوض', () {
      final env = AppEnvironment.fromValues(
        flavor: 'production',
        supabaseUrl: 'https://project.supabase.co',
        supabaseAnonKey: 'short',
      );
      expect(env.isValid, isFalse);
    });

    test('إعدادات صحيحة مقبولة', () {
      final env = AppEnvironment.fromValues(
        flavor: 'production',
        supabaseUrl: 'https://project.supabase.co',
        supabaseAnonKey: 'abcdefghijklmnopqrstuvwx',
      );
      expect(env.isValid, isTrue);
      expect(env.hasSupabase, isTrue);
    });

    test('لا يطبع المفتاح كاملًا', () {
      final env = AppEnvironment.fromValues(
        flavor: 'production',
        supabaseUrl: 'https://project.supabase.co',
        supabaseAnonKey: 'abcdefghijklmnopqrstuvwx',
      );
      expect(env.toString(), isNot(contains('abcdefghijklmnopqrstuvwx')));
      expect(env.toString(), contains('abcd…uvwx'));
    });
  });
}
