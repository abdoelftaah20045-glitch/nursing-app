import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../data/repositories/complaints_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_messages.dart';
import '../auth/validators.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// المساعدة والدعم: يفتح المستخدم طلبًا حقيقيًا يُخزَّن في جدول complaints.
class SupportPage extends ConsumerStatefulWidget {
  const SupportPage({super.key});

  @override
  ConsumerState<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends ConsumerState<SupportPage> {
  final _formKey = GlobalKey<FormState>();
  final _subject = TextEditingController();
  final _description = TextEditingController();
  ComplaintCategory _category = ComplaintCategory.serviceQuality;
  bool _sending = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _subject.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref
          .read(complaintsRepositoryProvider)
          .submit(
            subject: _subject.text,
            description: _description.text,
            category: _category,
          );
      if (mounted) setState(() => _sent = true);
    } on ComplaintsFailure {
      if (mounted) setState(() => _error = l10n.errorUnexpected);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _categoryLabel(AppLocalizations l10n, ComplaintCategory category) =>
      switch (category) {
        ComplaintCategory.serviceQuality => l10n.categoryServiceQuality,
        ComplaintCategory.safety => l10n.categorySafety,
        ComplaintCategory.billing => l10n.categoryBilling,
        ComplaintCategory.conduct => l10n.categoryConduct,
        ComplaintCategory.technical => l10n.categoryTechnical,
        ComplaintCategory.other => l10n.categoryOther,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppScaffold(
      title: l10n.supportTitle,
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            final role = ref.read(sessionProvider).value?.primaryRole;
            context.go(role == null ? Routes.signIn : Routes.homeFor(role));
          },
        ),
      ],
      body: _sent
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 56,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(l10n.supportSent, textAlign: TextAlign.center),
                    const SizedBox(height: 24),
                    OutlinedButton(
                      onPressed: () => context.go(Routes.settings),
                      child: Text(l10n.commonBack),
                    ),
                  ],
                ),
              ),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.supportIntro,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 20),
                          DropdownButtonFormField<ComplaintCategory>(
                            initialValue: _category,
                            decoration: InputDecoration(
                              labelText: l10n.supportCategory,
                            ),
                            items: [
                              for (final category in ComplaintCategory.values)
                                DropdownMenuItem(
                                  value: category,
                                  child: Text(_categoryLabel(l10n, category)),
                                ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _category = value);
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _subject,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: l10n.supportSubject,
                            ),
                            validator: (value) =>
                                fieldError(l10n, validateFullName(value)),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _description,
                            minLines: 4,
                            maxLines: 8,
                            decoration: InputDecoration(
                              labelText: l10n.supportDescription,
                            ),
                            validator: (value) {
                              final text = value?.trim() ?? '';
                              if (text.length < 10) {
                                return l10n.validationRequired;
                              }
                              return null;
                            },
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 16),
                            Text(
                              _error!,
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          ],
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: _sending ? null : _submit,
                            child: _sending
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(l10n.supportSubmit),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
