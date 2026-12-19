import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/branding.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../l10n/generated/app_localizations.dart';

/// شاشة الترحيب: تظهر مرة واحدة عند أول تثبيت، ثم لا تعود.
/// تُحفظ المشاهدة في التخزين المحلي قبل الانتقال، فلا تظهر بعد إعادة الفتح.
class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  Future<void> _go(BuildContext context, WidgetRef ref, String location) async {
    await ref.read(welcomeSeenProvider.notifier).markSeen();
    if (context.mounted) context.go(location);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final screenHeight = MediaQuery.sizeOf(context).height;
    // ارتفاع مساحة الهوية + شريط الحالة: الحشو العلوي بياخد مساحة من جوه
    // المساحة، فمن غير إضافته كان المحتوى بيتجاوزها بكسلات على الشاشات الصغيرة.
    final topInset = MediaQuery.paddingOf(context).top;
    final headerHeight = (screenHeight * 0.38).clamp(220.0, 420.0) + topInset;

    final points = <(IconData, String, String)>[
      (
        Icons.verified_user_outlined,
        l10n.welcomePointVerified,
        l10n.welcomePointVerifiedDesc,
      ),
      (Icons.bolt_outlined, l10n.welcomePointFast, l10n.welcomePointFastDesc),
      (
        Icons.location_on_outlined,
        l10n.welcomePointTrack,
        l10n.welcomePointTrackDesc,
      ),
    ];

    return Scaffold(
      body: Column(
        children: [
          // مساحة الهوية: تدرّج أزرق فاتح، شعار في دايرة بيضاء، الاسم والسطر.
          Container(
            height: headerHeight,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  theme.colorScheme.primaryContainer,
                  theme.colorScheme.surface,
                ],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: theme.colorScheme.shadow.withValues(
                                alpha: 0.12,
                              ),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        // الشعار الحقيقي (نفس صورة الأيقونة) بدل أيقونة درع مؤقتة.
                        child: ClipOval(
                          child: Image.asset(
                            Branding.logoAsset,
                            width: 120,
                            height: 120,
                            fit: BoxFit.cover,
                            semanticLabel: l10n.appTitle,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l10n.appTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.welcomeTagline,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 15,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - 24).clamp(
                        0.0,
                        double.infinity,
                      ),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final (icon, title, description) in points)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Card(
                                  elevation: 1,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 48,
                                          height: 48,
                                          decoration: BoxDecoration(
                                            color: theme
                                                .colorScheme
                                                .primaryContainer
                                                .withValues(alpha: 0.6),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            icon,
                                            size: 24,
                                            color: theme.colorScheme.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                title,
                                                style: theme
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(fontSize: 16),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                description,
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(fontSize: 13),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: () => _go(context, ref, Routes.signUp),
                        child: Text(l10n.welcomeStart),
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextButton(
                      onPressed: () => _go(context, ref, Routes.signIn),
                      child: Text(l10n.welcomeHaveAccount),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
