import '../models/patient_address.dart';
import '../models/patient_profile.dart';

class PatientFailure implements Exception {
  const PatientFailure({this.detail});

  final String? detail;

  @override
  String toString() => 'PatientFailure(${detail ?? ''})';
}

abstract class PatientRepository {
  Future<PatientProfile?> fetchMedicalProfile(String profileId);

  Future<void> saveMedicalProfile(PatientProfile profile);

  Future<List<PatientAddress>> fetchAddresses(String patientId);

  Future<void> saveAddress(PatientAddress address, {required String patientId});

  Future<void> deleteAddress(String addressId);
}
