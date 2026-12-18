import 'dart:ui';

/// أسماء اللغات بلغتها نفسها (endonyms).
/// لا تُترجم عن قصد: المستخدم يبحث عن لغته باسمها الذي يعرفه، حتى لو كانت
/// الواجهة الحالية بلغة لا يقرأها.
const Map<String, String> languageNames = <String, String>{
  'ar': 'العربية',
  'en': 'English',
  'fr': 'Français',
  'es': 'Español',
  'de': 'Deutsch',
};

String languageName(Locale locale) =>
    languageNames[locale.languageCode] ?? locale.languageCode;
