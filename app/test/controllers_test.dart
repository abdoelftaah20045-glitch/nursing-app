import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/core/localization/locale_controller.dart';
import 'package:nursing_app/core/providers.dart';
import 'package:nursing_app/core/theme/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('parseThemeMode', () {
    test('القيم المعروفة', () {
      expect(parseThemeMode('light'), ThemeMode.light);
      expect(parseThemeMode('dark'), ThemeMode.dark);
      expect(parseThemeMode('system'), ThemeMode.system);
    });

    test('أي قيمة أخرى تعني حسب النظام', () {
      expect(parseThemeMode(null), ThemeMode.system);
      expect(parseThemeMode('neon'), ThemeMode.system);
    });
  });

  group('resolveLocale', () {
    test('العربية هي الافتراضي', () {
      expect(resolveLocale(null), defaultLocale);
      expect(resolveLocale('it'), defaultLocale);
    });

    test('اللغات المدعومة', () {
      expect(resolveLocale('de'), const Locale('de'));
      expect(resolveLocale('fr'), const Locale('fr'));
    });
  });

  testWidgets('تغيير المظهر يُحفظ', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container
        .read(themeControllerProvider.notifier)
        .setMode(ThemeMode.light);
    final prefs = await container.read(sharedPreferencesProvider.future);
    expect(prefs.getString(ThemeController.storageKey), 'light');
  });

  testWidgets('تغيير اللغة يُحفظ', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container
        .read(localeControllerProvider.notifier)
        .setLocale(const Locale('es'));
    final prefs = await container.read(sharedPreferencesProvider.future);
    expect(prefs.getString(LocaleController.storageKey), 'es');
  });
}
