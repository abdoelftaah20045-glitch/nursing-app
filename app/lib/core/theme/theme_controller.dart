import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';

/// يقرأ قيمة المظهر المحفوظة. الافتراضي للمستخدم الجديد **نهاري**،
/// و"حسب النظام" اختيار صريح فقط. أي قيمة غير معروفة تعني نهاري.
ThemeMode parseThemeMode(String? value) => switch (value) {
  'dark' => ThemeMode.dark,
  'system' => ThemeMode.system,
  _ => ThemeMode.light,
};

final themeControllerProvider = NotifierProvider<ThemeController, ThemeMode>(
  ThemeController.new,
);

class ThemeController extends Notifier<ThemeMode> {
  static const String storageKey = 'app_theme_mode';

  /// يمنع قراءة القيمة المحفوظة من إلغاء اختيار المستخدم إن وصلت متأخرة.
  bool _chosen = false;

  @override
  ThemeMode build() {
    unawaited(_restore());
    return ThemeMode.light;
  }

  Future<void> _restore() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    if (!ref.mounted || _chosen) return;
    final restored = parseThemeMode(prefs.getString(storageKey));
    if (restored != state) state = restored;
  }

  Future<void> setMode(ThemeMode mode) async {
    _chosen = true;
    state = mode;
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setString(storageKey, mode.name);
  }
}
