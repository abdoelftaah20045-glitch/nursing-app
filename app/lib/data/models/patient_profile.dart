/// صف من public.patient_profiles: البيانات الصحية للمريض.
class PatientProfile {
  const PatientProfile({
    required this.profileId,
    this.dateOfBirth,
    this.gender = 'unspecified',
    this.bloodType,
    this.chronicConditions,
    this.allergies,
    this.currentMedications,
    this.mobilityNotes,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.notesForProvider,
    this.medicalShareConsent = false,
  });

  final String profileId;
  final DateTime? dateOfBirth;
  final String gender;
  final String? bloodType;
  final String? chronicConditions;
  final String? allergies;
  final String? currentMedications;
  final String? mobilityNotes;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final String? notesForProvider;
  final bool medicalShareConsent;

  factory PatientProfile.fromMap(Map<String, dynamic> map) => PatientProfile(
    profileId: map['profile_id'] as String,
    dateOfBirth: DateTime.tryParse((map['date_of_birth'] as String?) ?? ''),
    gender: (map['gender'] as String?) ?? 'unspecified',
    bloodType: map['blood_type'] as String?,
    chronicConditions: map['chronic_conditions'] as String?,
    allergies: map['allergies'] as String?,
    currentMedications: map['current_medications'] as String?,
    mobilityNotes: map['mobility_notes'] as String?,
    emergencyContactName: map['emergency_contact_name'] as String?,
    emergencyContactPhone: map['emergency_contact_phone'] as String?,
    notesForProvider: map['notes_for_provider'] as String?,
    medicalShareConsent: (map['medical_share_consent'] as bool?) ?? false,
  );

  Map<String, dynamic> toMap() => <String, dynamic>{
    'profile_id': profileId,
    'date_of_birth': dateOfBirth?.toIso8601String().substring(0, 10),
    'gender': gender,
    'blood_type': bloodType,
    'chronic_conditions': chronicConditions,
    'allergies': allergies,
    'current_medications': currentMedications,
    'mobility_notes': mobilityNotes,
    'emergency_contact_name': emergencyContactName,
    'emergency_contact_phone': emergencyContactPhone,
    'notes_for_provider': notesForProvider,
    'medical_share_consent': medicalShareConsent,
  };
}
