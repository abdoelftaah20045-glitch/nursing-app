import 'package:flutter/material.dart';

import '../../core/config/branding.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/generated/app_localizations.dart';

/// تظهر بين إقلاع التطبيق ووصول حالة الحساب.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            Image.asset(
              Branding.logoAsset,
              width: 96,
              height: 96,
              semanticLabel: l10n.appTitle,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.appTitle,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            LoadingView(message: l10n.splashLoading),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
