/// صف من public.patient_addresses: عنوان خدمة للمريض.
class PatientAddress {
  const PatientAddress({
    required this.id,
    required this.label,
    required this.addressLine,
    required this.city,
    this.district,
    this.latitude,
    this.longitude,
    this.accessNotes,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String addressLine;
  final String city;
  final String? district;
  final double? latitude;
  final double? longitude;
  final String? accessNotes;
  final bool isDefault;

  factory PatientAddress.fromMap(Map<String, dynamic> map) => PatientAddress(
    id: map['id'] as String,
    label: (map['label'] as String?) ?? '',
    addressLine: (map['address_line'] as String?) ?? '',
    city: (map['city'] as String?) ?? '',
    district: map['district'] as String?,
    latitude: (map['latitude'] as num?)?.toDouble(),
    longitude: (map['longitude'] as num?)?.toDouble(),
    accessNotes: map['access_notes'] as String?,
    isDefault: (map['is_default'] as bool?) ?? false,
  );

  Map<String, dynamic> toMap({required String patientId}) => <String, dynamic>{
    'patient_id': patientId,
    'label': label.trim(),
    'address_line': addressLine.trim(),
    'city': city.trim(),
    'district': district?.trim(),
    'latitude': latitude,
    'longitude': longitude,
    'access_notes': accessNotes?.trim(),
    'is_default': isDefault,
  };
}
