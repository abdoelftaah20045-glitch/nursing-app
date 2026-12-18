import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/patient_profile.dart';
import '../../data/repositories/patient_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_messages.dart';
import '../auth/validators.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// الملف الصحي للمريض: بياناته الشخصية والطبية، وموافقته على مشاركتها.
class PatientProfilePage extends ConsumerStatefulWidget {
  const PatientProfilePage({super.key});

  @override
  ConsumerState<PatientProfilePage> createState() => _PatientProfilePageState();
}

class _PatientProfilePageState extends ConsumerState<PatientProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _allergies = TextEditingController();
  final _chronic = TextEditingController();
  final _medications = TextEditingController();
  final _mobility = TextEditingController();
  final _notes = TextEditingController();
  final _emergencyName = TextEditingController();
  final _emergencyPhone = TextEditingController();

  Future<PatientProfile?>? _future;
  bool _loaded = false;
  bool _consent = false;
  String _gender = 'unspecified';
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final userId = ref.read(sessionProvider).value?.session?.userId;
    if (userId == null) {
      setState(() => _future = Future.value(null));
      return;
    }
    setState(() {
      _future = ref.read(patientRepositoryProvider).fetchMedicalProfile(userId);
    });
  }

  /// تُملأ الحقول مرة واحدة فقط، حتى لا يمسح أي إعادة بناء ما كتبه المستخدم.
  void _fill(PatientProfile? profile) {
    if (_loaded) return;
    _loaded = true;
    if (profile == null) return;
    _allergies.text = profile.allergies ?? '';
    _chronic.text = profile.chronicConditions ?? '';
    _medications.text = profile.currentMedications ?? '';
    _mobility.text = profile.mobilityNotes ?? '';
    _notes.text = profile.notesForProvider ?? '';
    _emergencyName.text = profile.emergencyContactName ?? '';
    _emergencyPhone.text = profile.emergencyContactPhone ?? '';
    _consent = profile.medicalShareConsent;
    _gender = profile.gender;
  }

  @override
  void dispose() {
    _allergies.dispose();
    _chronic.dispose();
    _medications.dispose();
    _mobility.dispose();
    _notes.dispose();
    _emergencyName.dispose();
    _emergencyPhone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = AppLocalizations.of(context);
    final userId = ref.read(sessionProvider).value?.session?.userId;
    if (userId == null) return;

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(patientRepositoryProvider)
          .saveMedicalProfile(
            PatientProfile(
              profileId: userId,
              gender: _gender,
              allergies: _allergies.text,
              chronicConditions: _chronic.text,
              currentMedications: _medications.text,
              mobilityNotes: _mobility.text,
              notesForProvider: _notes.text,
              emergencyContactName: _emergencyName.text,
              emergencyContactPhone: _emergencyPhone.text,
              medicalShareConsent: _consent,
            ),
          );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
      }
    } on PatientFailure catch (failure) {
      if (mounted) {
        setState(() => _error = failure.detail ?? l10n.errorUnexpected);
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
      title: l10n.patientMedicalTitle,
      actions: [
        IconButton(
          tooltip: l10n.addressesTitle,
          icon: const Icon(Icons.location_on_outlined),
          onPressed: () => context.go(Routes.addresses),
        ),
      ],
      body: FutureBuilder<PatientProfile?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return LoadingView(message: l10n.commonLoading);
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: l10n.errorNetwork,
              retryLabel: l10n.commonRetry,
              onRetry: _load,
            );
          }
          _fill(snapshot.data);

          return SafeArea(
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
                        Card(
                          child: SwitchListTile(
                            value: _consent,
                            onChanged: (value) =>
                                setState(() => _consent = value),
                            title: Text(l10n.medicalConsentSwitch),
                            subtitle: Text(l10n.medicalConsentBody),
                            secondary: const Icon(Icons.privacy_tip_outlined),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.medicalSectionTitle,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _gender,
                          decoration: InputDecoration(
                            labelText: l10n.fieldGender,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'female',
                              child: Text(l10n.genderFemale),
                            ),
                            DropdownMenuItem(
                              value: 'male',
                              child: Text(l10n.genderMale),
                            ),
                            DropdownMenuItem(
                              value: 'unspecified',
                              child: Text(l10n.genderUnspecified),
                            ),
                          ],
                          onChanged: (value) =>
                              setState(() => _gender = value ?? 'unspecified'),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _allergies,
                          decoration: InputDecoration(
                            labelText: l10n.fieldAllergies,
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _chronic,
                          decoration: InputDecoration(
                            labelText: l10n.fieldChronic,
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _medications,
                          decoration: InputDecoration(
                            labelText: l10n.fieldMedications,
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _mobility,
                          decoration: InputDecoration(
                            labelText: l10n.fieldMobility,
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _notes,
                          decoration: InputDecoration(
                            labelText: l10n.fieldNotesForProvider,
                          ),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.fieldEmergencyName,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _emergencyName,
                          decoration: InputDecoration(
                            labelText: l10n.fieldEmergencyName,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emergencyPhone,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: l10n.fieldEmergencyPhone,
                            hintText: l10n.authPhoneHint,
                          ),
                          validator: (value) =>
                              fieldError(l10n, validateOptionalPhone(value)),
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
                          onPressed: _saving ? null : _save,
                          child: _saving
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(l10n.commonSave),
                        ),
                      ],
                    ),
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
