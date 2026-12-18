import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_environment.dart';
import 'core/providers.dart';

/// نقطة البداية.
///
/// لا يوجد أي مفتاح في هذا الملف ولا في المستودع: القيم تصل وقت البناء
/// عبر --dart-define، وتُضبط من أسرار GitHub Actions عند البناء من CI.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final environment = AppEnvironment.fromEnvironment();
  // من غير إعدادات خادم: وضع العرض التجريبي ببيانات محلية في الذاكرة.
  final demoMode = !environment.hasSupabase;
  final overrides = [
    appEnvironmentProvider.overrideWithValue(environment),
    demoModeProvider.overrideWithValue(demoMode),
  ];

  if (!demoMode && environment.isValid) {
    await Supabase.initialize(
      url: environment.supabaseUrl,
      anonKey: environment.supabaseAnonKey,
    );
    overrides.add(
      supabaseClientProvider.overrideWithValue(Supabase.instance.client),
    );
  }

  runApp(ProviderScope(overrides: overrides, child: const NursingApp()));
}
