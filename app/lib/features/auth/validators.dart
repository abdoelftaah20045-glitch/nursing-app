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

/// ينظّف رقم التليفون ويحوّله إلى صيغة E.164 قدر الإمكان.
/// يقبل: `+201012345678`، `00201012345678`، `201012345678`، `01012345678`،
/// ويتجاهل المسافات والشرطات والأقواس.
/// الرقم المحلي المصري (01...) يُحوّل إلى +20، وأي رقم بلا كود دولة يُسبق بـ +.
String normalizePhone(String? value) {
  var text = (value ?? '').trim();
  if (text.isEmpty) return '';
  text = text.replaceAll(RegExp(r'[\s\-().]'), '');
  if (text.startsWith('00')) text = '+${text.substring(2)}';
  if (text.startsWith('+')) {
    final digits = text.substring(1).replaceAll(RegExp(r'[^0-9]'), '');
    return digits.isEmpty ? '' : '+$digits';
  }
  final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return '';
  if (digits.startsWith('20')) return '+$digits';
  if (digits.startsWith('0')) return '+20${digits.substring(1)}';
  if (digits.length == 10 && digits.startsWith('1')) return '+20$digits';
  return '+$digits';
}

/// الهاتف اختياري، وإن كُتب فيجب أن يكون بصيغة دولية بعد التنظيف.
FieldError? validateOptionalPhone(String? value) {
  final raw = value?.trim() ?? '';
  if (raw.isEmpty) return null;
  final text = normalizePhone(raw);
  if (!_e164Pattern.hasMatch(text)) return FieldError.invalidPhone;
  return null;
}
