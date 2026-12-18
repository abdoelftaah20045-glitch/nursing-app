import 'package:flutter/services.dart';

/// يسمح بالأرقام وعلامة + في أول الرقم فقط، مع المسافات والشرطات والأقواس.
/// أي حرف آخر يُرفض بدل أن يتحول لرقم خاطئ عند الإرسال.
class PhoneInputFormatter extends TextInputFormatter {
  const PhoneInputFormatter();

  static final RegExp _allowed = RegExp(r'[0-9+\-() ]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final filtered = newValue.text.split('').where(_allowed.hasMatch).join();
    // علامة + مسموحة مرة واحدة وفي أول الرقم فقط.
    final plusIndex = filtered.indexOf('+');
    final cleaned = plusIndex <= 0
        ? filtered
        : filtered.replaceRange(plusIndex, plusIndex + 1, '');
    if (cleaned == newValue.text) return newValue;
    return TextEditingValue(
      text: cleaned,
      selection: TextSelection.collapsed(offset: cleaned.length),
    );
  }
}
