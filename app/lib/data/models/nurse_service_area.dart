/// منطقة عمل الممرض: وصف إداري عام (محافظة/مدينة/أحياء) وليس عنوان سكن.
class NurseServiceArea {
  const NurseServiceArea({
    required this.providerId,
    required this.governorate,
    required this.city,
    this.neighborhoods = const <String>[],
  });

  final String providerId;
  final String governorate;
  final String city;
  final List<String> neighborhoods;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'provider_id': providerId,
    'governorate': governorate.trim(),
    'city': city.trim(),
    'neighborhoods': neighborhoods,
  };

  factory NurseServiceArea.fromMap(Map<String, dynamic> map) =>
      NurseServiceArea(
        providerId: map['provider_id'] as String,
        governorate: (map['governorate'] as String?) ?? '',
        city: (map['city'] as String?) ?? '',
        neighborhoods:
            (map['neighborhoods'] as List?)?.cast<String>() ?? const <String>[],
      );
}
