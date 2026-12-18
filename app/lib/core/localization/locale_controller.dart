import 'dart:async';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';

/// العربية هي اللغة الافتراضية. باقي اللغات المدعومة في app_localizations.
const Locale defaultLocale = Locale('ar');

const List<Locale> supportedLocales = <Locale>[
  Locale('ar'),
  Locale('en'),
  Locale('fr'),
  Locale('es'),
  Locale('de'),
];

Locale resolveLocale(String? code) {
  if (code == null || code.isEmpty) return defaultLocale;
  for (final locale in supportedLocales) {
    if (locale.languageCode == code) return locale;
  }
  return defaultLocale;
}

final localeControllerProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

class LocaleController extends Notifier<Locale> {
  static const String storageKey = 'app_locale';

  /// يمنع قراءة القيمة المحفوظة من إلغاء اختيار المستخدم إن وصلت متأخرة.
  bool _chosen = false;

  @override
  Locale build() {
    unawaited(_restore());
    return defaultLocale;
  }

  Future<void> _restore() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    if (!ref.mounted || _chosen) return;
    final restored = resolveLocale(prefs.getString(storageKey));
    if (restored != state) state = restored;
  }

  Future<void> setLocale(Locale locale) async {
    final resolved = resolveLocale(locale.languageCode);
    _chosen = true;
    state = resolved;
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setString(storageKey, resolved.languageCode);
  }
}
