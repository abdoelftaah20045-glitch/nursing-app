import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config/app_environment.dart';
import 'core/providers.dart';

/// نقطة البداية.
///
/// لا يوجد أي مفتاح في هذا الملف ولا في المستودع: كل القيم تصل وقت البناء
/// عبر --dart-define، وتُضبط من أسرار GitHub Actions عند البناء من CI.
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    ProviderScope(
      overrides: [
        appEnvironmentProvider.overrideWithValue(
          AppEnvironment.fromEnvironment(),
        ),
      ],
      child: const NursingApp(),
    ),
  );
}
