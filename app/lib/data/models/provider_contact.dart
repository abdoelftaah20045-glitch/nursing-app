/// بيانات التواصل مع مقدّم الخدمة — تُرجع فقط بعد قبول الحجز وأثناءه.
class ProviderContact {
  const ProviderContact({required this.name, this.phone});

  final String name;
  final String? phone;

  factory ProviderContact.fromMap(Map<String, dynamic> map) => ProviderContact(
    name: (map['provider_name'] as String?) ?? '',
    phone: map['provider_phone'] as String?,
  );
}
