/// صف من public.profiles.
class Profile {
  const Profile({
    required this.id,
    required this.fullName,
    this.phone,
    required this.locale,
    required this.isActive,
  });

  final String id;
  final String fullName;
  final String? phone;
  final String locale;
  final bool isActive;

  factory Profile.fromMap(Map<String, dynamic> map) => Profile(
    id: map['id'] as String,
    fullName: (map['full_name'] as String?)?.trim() ?? '',
    phone: (map['phone'] as String?)?.trim(),
    locale: (map['locale'] as String?) ?? 'ar',
    isActive: (map['is_active'] as bool?) ?? true,
  );

  Profile copyWith({String? fullName, String? phone, String? locale}) =>
      Profile(
        id: id,
        fullName: fullName ?? this.fullName,
        phone: phone ?? this.phone,
        locale: locale ?? this.locale,
        isActive: isActive,
      );
}
