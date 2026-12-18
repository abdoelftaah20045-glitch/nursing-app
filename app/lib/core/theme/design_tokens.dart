import 'package:flutter/material.dart';

/// نظام التصميم الواحد للتطبيق: مسافات، أنصاف أقطار، أحجام، أيقونات، ظل.
/// أي رقم في أي شاشة لازم يجي من هنا — مفيش أرقام عشوائية.
class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;

  /// حشو الشاشة الأفقي/الرأسي المعتاد.
  static const EdgeInsets screen = EdgeInsets.all(m);
  static const EdgeInsets screenTight = EdgeInsets.fromLTRB(m, s, m, l);
  static const EdgeInsets card = EdgeInsets.all(m);
}

class AppRadius {
  const AppRadius._();

  static const double card = 16;
  static const double cardLarge = 18;
  static const double control = 14;
  static const double pill = 999;

  static BorderRadius get cardBorder => BorderRadius.circular(card);
  static BorderRadius get cardLargeBorder => BorderRadius.circular(cardLarge);
  static BorderRadius get controlBorder => BorderRadius.circular(control);
  static BorderRadius get pillBorder => BorderRadius.circular(pill);
}

class AppSizes {
  const AppSizes._();

  /// ارتفاع موحّد للأزرار والحقول.
  static const double control = 52;
  static const double icon = 20;
  static const double iconLarge = 24;
  static const double iconTile = 40;
  static const double avatar = 44;
  static const double avatarLarge = 88;
  static const double cover = 104;
  static const double bottomBar = 68;
  static const double chipHeight = 26;
}

class AppElevation {
  const AppElevation._();

  /// ظل خفيف واحد لكل البطاقات.
  static const List<BoxShadow> soft = [
    BoxShadow(color: Color(0x0F1B3A66), blurRadius: 12, offset: Offset(0, 4)),
  ];
}

/// مقياس الخطوط: 24 عنوان شاشة، 18 عنوان قسم، 15 نص، 13 ثانوي.
class AppText {
  const AppText._();

  static const double screenTitle = 24;
  static const double sectionTitle = 18;
  static const double body = 15;
  static const double secondary = 13;
}
