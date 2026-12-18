/// تحقق من صحة المدخلات، منفصل عن الواجهة حتى يُختبر وحده.
enum FieldError {
  required,
  invalidEmail,
  passwordTooShort,
  invalidPhone,
  tooLong,
}

final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');
final RegExp _e164Pattern = RegExp(r'^\+[1-9][0-9]{7,14}$');

FieldError? validateEmail(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return FieldError.required;
  if (!_emailPattern.hasMatch(text)) return FieldError.invalidEmail;
  return null;
}

/// ٨ أحرف على الأقل — نفس الحد الذي يفرضه Supabase افتراضيًا.
FieldError? validatePassword(String? value) {
  final text = value ?? '';
  if (text.isEmpty) return FieldError.required;
  if (text.length < 8) return FieldError.passwordTooShort;
  return null;
}

FieldError? validateFullName(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return FieldError.required;
  if (text.length > 120) return FieldError.tooLong;
  return null;
}

/// الهاتف اختياري، وإن كُتب فيجب أن يكون بصيغة دولية تبدأ بـ +.
FieldError? validateOptionalPhone(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return null;
  if (!_e164Pattern.hasMatch(text)) return FieldError.invalidPhone;
  return null;
}
