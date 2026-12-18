import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/localization/locale_controller.dart';
import 'core/providers.dart';
import 'core/router/app_router.dart';
import 'core/router/routes.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/auth_callback_page.dart';
import 'l10n/generated/app_localizations.dart';

class NursingApp extends ConsumerStatefulWidget {
  const NursingApp({super.key});

  @override
  ConsumerState<NursingApp> createState() => _NursingAppState();
}

class _NursingAppState extends ConsumerState<NursingApp> {
  StreamSubscription<Uri>? _links;

  @override
  void initState() {
    super.initState();
    // روابط العودة من البريد (تأكيد الحساب / إعادة تعيين كلمة المرور).
    // Supabase يعالج التوكن بنفسه، وهنا نوجّه المستخدم لشاشة النتيجة.
    _links = ref
        .read(deepLinkStreamProvider)
        .listen(_handleLink, onError: (Object _) {});
  }

  void _handleLink(Uri uri) {
    if (!isAuthCallbackLink(uri)) return;
    if (!mounted) return;
    ref.read(routerProvider).go('${Routes.authCallback}?${uri.fragment}');
  }

  @override
  void dispose() {
    _links?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final environment = ref.watch(appEnvironmentProvider);
    final demoMode = ref.watch(demoModeProvider);
    if (!environment.isValid && !demoMode) {
      return _MissingConfigApp(reason: environment.validationError ?? '');
    }

    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeControllerProvider);
    final themeMode = ref.watch(themeControllerProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
      builder: (context, child) => demoMode
          ? DemoModeBanner(child: child ?? const SizedBox.shrink())
          : child ?? const SizedBox.shrink(),
    );
  }
}

/// نسخة بإعدادات ناقصة: تقول ذلك بوضوح بدل أن تتعطل عند الإقلاع.
class _MissingConfigApp extends StatelessWidget {
  const _MissingConfigApp({required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      locale: defaultLocale,
      supportedLocales: supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.settings_ethernet, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        l10n.errorConfigMissing,
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        reason,
                        textDirection: TextDirection.ltr,
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// شريط رقيق يقول بوضوح إن البيانات وهمية — يختفي تلقائيًا مع إعدادات الخادم.
class DemoModeBanner extends StatelessWidget {
  const DemoModeBanner({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = AppStatusColors.of(context);
    return Material(
      color: theme.scaffoldBackgroundColor,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: status.warningSurface,
            padding: EdgeInsets.fromLTRB(
              12,
              MediaQuery.paddingOf(context).top + 4,
              12,
              4,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.science_outlined, size: 15, color: status.warning),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l10n.demoModeBanner,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: status.warning,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
