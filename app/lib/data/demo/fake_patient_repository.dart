import 'package:nursing_app/data/models/patient_address.dart';
import 'package:nursing_app/data/models/patient_profile.dart';
import 'package:nursing_app/data/repositories/patient_repository.dart';

class FakePatientRepository implements PatientRepository {
  FakePatientRepository({
    PatientProfile? profile,
    List<PatientAddress>? addresses,
  }) : addresses = addresses ?? <PatientAddress>[] {
    _profile = profile;
  }

  PatientProfile? _profile;
  final List<PatientAddress> addresses;
  PatientProfile? lastSaved;
  String? deletedId;
  bool fail = false;

  @override
  Future<PatientProfile?> fetchMedicalProfile(String profileId) async {
    if (fail) throw const PatientFailure();
    return _profile;
  }

  @override
  Future<void> saveMedicalProfile(PatientProfile profile) async {
    if (fail) throw const PatientFailure();
    _profile = profile;
    lastSaved = profile;
  }

  @override
  Future<List<PatientAddress>> fetchAddresses(String patientId) async {
    if (fail) throw const PatientFailure();
    return List<PatientAddress>.unmodifiable(addresses);
  }

  @override
  Future<void> saveAddress(
    PatientAddress address, {
    required String patientId,
  }) async {
    if (fail) throw const PatientFailure();
    addresses.add(address);
  }

  @override
  Future<void> deleteAddress(String addressId) async {
    if (fail) throw const PatientFailure();
    deletedId = addressId;
    addresses.removeWhere((address) => address.id == addressId);
  }
}
