import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/patient_address.dart';
import '../../data/repositories/patient_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// عناوين الخدمة: إضافة وتعديل وحذف، والافتراضي منها واحد فقط.
class AddressesPage extends ConsumerStatefulWidget {
  const AddressesPage({super.key});

  @override
  ConsumerState<AddressesPage> createState() => _AddressesPageState();
}

class _AddressesPageState extends ConsumerState<AddressesPage> {
  Future<List<PatientAddress>>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final userId = ref.read(sessionProvider).value?.session?.userId;
    if (userId == null) {
      setState(() => _future = Future.value(const <PatientAddress>[]));
      return;
    }
    setState(() {
      _future = ref.read(patientRepositoryProvider).fetchAddresses(userId);
    });
  }

  Future<void> _openEditor({PatientAddress? existing}) async {
    final userId = ref.read(sessionProvider).value?.session?.userId;
    if (userId == null) return;

    final result = await showModalBottomSheet<PatientAddress>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: _AddressForm(existing: existing),
      ),
    );
    if (result == null) return;

    try {
      await ref
          .read(patientRepositoryProvider)
          .saveAddress(result, patientId: userId);
      _load();
    } on PatientFailure {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorUnexpected)),
        );
      }
    }
  }

  Future<void> _delete(PatientAddress address) async {
    try {
      await ref.read(patientRepositoryProvider).deleteAddress(address.id);
      _load();
    } on PatientFailure {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorUnexpected)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppScaffold(
      title: l10n.addressesTitle,
      actions: [
        IconButton(
          tooltip: l10n.addressAdd,
          icon: const Icon(Icons.add_location_alt_outlined),
          onPressed: () => _openEditor(),
        ),
      ],
      body: FutureBuilder<List<PatientAddress>>(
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
          final addresses = snapshot.data ?? const <PatientAddress>[];
          if (addresses.isEmpty) {
            return EmptyView(
              icon: Icons.location_off_outlined,
              title: l10n.addressEmpty,
              action: FilledButton(
                onPressed: () => _openEditor(),
                child: Text(l10n.addressAdd),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: addresses.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final address = addresses[index];
              return Card(
                child: ListTile(
                  leading: Icon(
                    address.isDefault
                        ? Icons.home_filled
                        : Icons.home_outlined,
                  ),
                  title: Text(address.label),
                  subtitle: Text(
                    [address.addressLine, address.city, address.district]
                        .whereType<String>()
                        .where((part) => part.isNotEmpty)
                        .join(' — '),
                  ),
                  onTap: () => _openEditor(existing: address),
                  trailing: IconButton(
                    tooltip: l10n.addressDelete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(address),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _AddressForm extends StatefulWidget {
  const _AddressForm({this.existing});

  final PatientAddress? existing;

  @override
  State<_AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends State<_AddressForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _label;
  late final TextEditingController _line;
  late final TextEditingController _city;
  late final TextEditingController _district;
  late final TextEditingController _notes;
  late bool _isDefault;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _label = TextEditingController(text: existing?.label ?? '');
    _line = TextEditingController(text: existing?.addressLine ?? '');
    _city = TextEditingController(text: existing?.city ?? '');
    _district = TextEditingController(text: existing?.district ?? '');
    _notes = TextEditingController(text: existing?.accessNotes ?? '');
    _isDefault = existing?.isDefault ?? false;
  }

  @override
  void dispose() {
    _label.dispose();
    _line.dispose();
    _city.dispose();
    _district.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      PatientAddress(
        id: widget.existing?.id ?? '',
        label: _label.text,
        addressLine: _line.text,
        city: _city.text,
        district: _district.text,
        accessNotes: _notes.text,
        isDefault: _isDefault,
        latitude: widget.existing?.latitude,
        longitude: widget.existing?.longitude,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _label,
                decoration: InputDecoration(labelText: l10n.addressLabel),
                validator: (value) => (value?.trim().isEmpty ?? true)
                    ? l10n.validationRequired
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _line,
                decoration: InputDecoration(labelText: l10n.addressLine),
                validator: (value) => (value?.trim().isEmpty ?? true)
                    ? l10n.validationRequired
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _city,
                decoration: InputDecoration(labelText: l10n.addressCity),
                validator: (value) => (value?.trim().isEmpty ?? true)
                    ? l10n.validationRequired
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _district,
                decoration: InputDecoration(labelText: l10n.addressDistrict),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                decoration: InputDecoration(labelText: l10n.addressAccessNotes),
                maxLines: 2,
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                value: _isDefault,
                onChanged: (value) => setState(() => _isDefault = value),
                title: Text(l10n.addressDefault),
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: _submit, child: Text(l10n.commonSave)),
            ],
          ),
        ),
      ),
    );
  }
}
