import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../data/repositories/institution_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// تسجيل مؤسسة جديدة: ينشئ المؤسسة بحالة انتظار ويربط الحساب بها كأول موظف.
class InstitutionRegisterPage extends ConsumerStatefulWidget {
  const InstitutionRegisterPage({super.key});

  @override
  ConsumerState<InstitutionRegisterPage> createState() =>
      _InstitutionRegisterPageState();
}

class _InstitutionRegisterPageState
    extends ConsumerState<InstitutionRegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _address = TextEditingController();
  String _type = 'agency';
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _city.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(institutionRepositoryProvider)
          .register(
            name: _name.text,
            type: _type,
            contactEmail: _email.text.isEmpty ? null : _email.text,
            contactPhone: _phone.text.isEmpty ? null : _phone.text,
            addressLine: _address.text.isEmpty ? null : _address.text,
            city: _city.text.isEmpty ? null : _city.text,
          );
      ref.read(sessionProvider.notifier).refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.institutionRegistered)));
      final role = ref.read(sessionProvider).value?.primaryRole;
      context.go(role == null ? Routes.signIn : Routes.homeFor(role));
    } on InstitutionFailure {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.errorUnexpected)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppScaffold(
      title: l10n.institutionRegisterTitle,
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.institutionRegisterIntro,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _name,
                      decoration: InputDecoration(
                        labelText: l10n.institutionName,
                      ),
                      validator: (value) {
                        final text = (value ?? '').trim();
                        if (text.length < 2 || text.length > 200) {
                          return l10n.validationRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.institutionType,
                      ),
                      child: DropdownButton<String>(
                        isExpanded: true,
                        underline: const SizedBox.shrink(),
                        value: _type,
                        items: [
                          DropdownMenuItem(
                            value: 'agency',
                            child: Text(l10n.institutionTypeAgency),
                          ),
                          DropdownMenuItem(
                            value: 'hospital',
                            child: Text(l10n.institutionTypeHospital),
                          ),
                        ],
                        onChanged: (value) =>
                            setState(() => _type = value ?? 'agency'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: l10n.institutionContactEmail,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: l10n.institutionContactPhone,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _city,
                      decoration: InputDecoration(
                        labelText: l10n.institutionCity,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _address,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: l10n.institutionAddress,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _saving ? null : _submit,
                      child: Text(l10n.commonSave),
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
