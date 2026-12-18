import 'package:flutter/material.dart';

import 'design_tokens.dart';

/// هوية التطبيق: أزرق طبي + أبيض، وخط Noto Sans Arabic.
/// كل الألوان والأحجام هنا فقط؛ لا لون مكتوب داخل أي شاشة.
///
/// القواعد (قرار المالك):
/// - أزرق أساسي #0B5FD9، أسطح فاتحة #EAF2FE، خلفية #F6F8FB، حبر #0F1B2D.
/// - أخضر للنجاح وبرتقالي للتحذير، بنسخ فاتحة/غامقة تُحقق تباين WCAG AA.
/// - الدارك أسطح غامقة مزرّقة (لا أسود صافٍ)، ونصّه فاتح مريح.
class AppColors {
  const AppColors._();

  static const Color brand = Color(0xFF0B5FD9);
  static const Color brandDark = Color(0xFF0848A6);
  static const Color surfaceTint = Color(0xFFEAF2FE);
  static const Color canvas = Color(0xFFF6F8FB);
  static const Color ink = Color(0xFF0F1B2D);
  static const Color inkSoft = Color(0xFF44536B);
  static const Color outline = Color(0xFFD7E1F0);

  /// نجاح: أخضر غامق كفاية على الأبيض، وفاتح كفاية على الدارك.
  static const Color success = Color(0xFF0B7A54);
  static const Color successDark = Color(0xFF3DDC97);
  static const Color successSurface = Color(0xFFE6F6EF);
  static const Color successSurfaceDark = Color(0xFF10322A);

  /// تحذير: برتقالي غامق على الأبيض، وذهبي فاتح على الدارك.
  static const Color warning = Color(0xFF9A4E00);
  static const Color warningDark = Color(0xFFF5B45B);
  static const Color warningSurface = Color(0xFFFFF1DF);
  static const Color warningSurfaceDark = Color(0xFF3A2A12);

  /// أسطح الدارك: أزرق مزرق غامق بدل الأسود.
  static const Color darkCanvas = Color(0xFF0B1420);
  static const Color darkSurface = Color(0xFF121D2D);
  static const Color darkSurfaceHigh = Color(0xFF18263A);
  static const Color darkOutline = Color(0xFF2A3A52);
  static const Color darkInk = Color(0xFFE9F0FA);
  static const Color darkInkSoft = Color(0xFFA9B8CD);
}

/// ألوان الحالة (نجاح/تحذير) متاحة لأي شاشة من الثيم بدل ألوان مكتوبة.
@immutable
class AppStatusColors extends ThemeExtension<AppStatusColors> {
  const AppStatusColors({
    required this.success,
    required this.onSuccess,
    required this.successSurface,
    required this.warning,
    required this.onWarning,
    required this.warningSurface,
  });

  final Color success;
  final Color onSuccess;
  final Color successSurface;
  final Color warning;
  final Color onWarning;
  final Color warningSurface;

  static const AppStatusColors light = AppStatusColors(
    success: AppColors.success,
    onSuccess: Colors.white,
    successSurface: AppColors.successSurface,
    warning: AppColors.warning,
    onWarning: Colors.white,
    warningSurface: AppColors.warningSurface,
  );

  static const AppStatusColors dark = AppStatusColors(
    success: AppColors.successDark,
    onSuccess: Color(0xFF04231A),
    successSurface: AppColors.successSurfaceDark,
    warning: AppColors.warningDark,
    onWarning: Color(0xFF2A1A05),
    warningSurface: AppColors.warningSurfaceDark,
  );

  static AppStatusColors of(BuildContext context) =>
      Theme.of(context).extension<AppStatusColors>() ?? light;

  @override
  AppStatusColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successSurface,
    Color? warning,
    Color? onWarning,
    Color? warningSurface,
  }) => AppStatusColors(
    success: success ?? this.success,
    onSuccess: onSuccess ?? this.onSuccess,
    successSurface: successSurface ?? this.successSurface,
    warning: warning ?? this.warning,
    onWarning: onWarning ?? this.onWarning,
    warningSurface: warningSurface ?? this.warningSurface,
  );

  @override
  AppStatusColors lerp(AppStatusColors? other, double t) {
    if (other == null) return this;
    return AppStatusColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successSurface: Color.lerp(successSurface, other.successSurface, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningSurface: Color.lerp(warningSurface, other.warningSurface, t)!,
    );
  }
}

class AppTheme {
  const AppTheme._();

  /// اللون الأساسي للهوية. مفتوح للاختبارات (تباين الألوان).
  static const Color seedColor = AppColors.brand;

  static const String fontFamily = 'NotoSansArabic';

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ColorScheme _lightScheme() => const ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.brand,
    onPrimary: Colors.white,
    primaryContainer: AppColors.surfaceTint,
    onPrimaryContainer: AppColors.brandDark,
    secondary: AppColors.brandDark,
    onSecondary: Colors.white,
    secondaryContainer: AppColors.surfaceTint,
    onSecondaryContainer: AppColors.ink,
    tertiary: AppColors.success,
    onTertiary: Colors.white,
    error: Color(0xFFB3261E),
    onError: Colors.white,
    errorContainer: Color(0xFFFDE8E6),
    onErrorContainer: Color(0xFF6B1710),
    surface: Colors.white,
    onSurface: AppColors.ink,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Color(0xFFFBFCFE),
    surfaceContainer: AppColors.canvas,
    surfaceContainerHigh: AppColors.surfaceTint,
    surfaceContainerHighest: Color(0xFFDDE8F8),
    onSurfaceVariant: AppColors.inkSoft,
    outline: Color(0xFF6B7F99),
    outlineVariant: AppColors.outline,
    shadow: Color(0x14243F63),
    scrim: Color(0x66243F63),
    inverseSurface: AppColors.ink,
    onInverseSurface: Colors.white,
    inversePrimary: Color(0xFF9DC0FF),
  );

  static ColorScheme _darkScheme() => const ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF8FB8FF),
    onPrimary: Color(0xFF04234F),
    primaryContainer: Color(0xFF12315E),
    onPrimaryContainer: Color(0xFFD6E5FF),
    secondary: Color(0xFFA9C7F5),
    onSecondary: Color(0xFF0A2547),
    secondaryContainer: Color(0xFF1B3455),
    onSecondaryContainer: Color(0xFFDCE9FB),
    tertiary: AppColors.successDark,
    onTertiary: Color(0xFF04231A),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF4A0B06),
    errorContainer: Color(0xFF5C1710),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: AppColors.darkSurface,
    onSurface: AppColors.darkInk,
    surfaceContainerLowest: AppColors.darkCanvas,
    surfaceContainerLow: Color(0xFF0F1927),
    surfaceContainer: AppColors.darkCanvas,
    surfaceContainerHigh: AppColors.darkSurfaceHigh,
    surfaceContainerHighest: Color(0xFF1F3049),
    onSurfaceVariant: AppColors.darkInkSoft,
    outline: Color(0xFF6C82A0),
    outlineVariant: AppColors.darkOutline,
    shadow: Color(0x66000000),
    scrim: Color(0x99000000),
    inverseSurface: AppColors.darkInk,
    onInverseSurface: AppColors.ink,
    inversePrimary: AppColors.brand,
  );

  static ThemeData _build(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? _lightScheme()
        : _darkScheme();
    final text = _textTheme(scheme);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: fontFamily,
      textTheme: text,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? AppColors.canvas
          : AppColors.darkCanvas,
      canvasColor: brightness == Brightness.light
          ? AppColors.canvas
          : AppColors.darkCanvas,
      extensions: <ThemeExtension<dynamic>>[
        brightness == Brightness.light
            ? AppStatusColors.light
            : AppStatusColors.dark,
      ],
      visualDensity: VisualDensity.adaptivePlatformDensity,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: brightness == Brightness.light
            ? Colors.white
            : AppColors.darkSurface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          iconSize: AppSizes.iconLarge,
          minimumSize: const Size(44, 44),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: brightness == Brightness.light
            ? Colors.white
            : AppColors.darkSurface,
        indicatorColor: scheme.primaryContainer,
        elevation: 0.5,
        labelTextStyle: WidgetStatePropertyAll(
          text.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.primary,
        unselectedLabelColor: scheme.onSurfaceVariant,
        indicatorColor: scheme.primary,
        dividerColor: scheme.outlineVariant,
        labelStyle: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        unselectedLabelStyle: text.titleSmall,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: AppRadius.controlBorder,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.controlBorder,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.controlBorder,
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        filled: true,
        fillColor: brightness == Brightness.light
            ? Colors.white
            : AppColors.darkSurfaceHigh,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: 14,
        ),
        labelStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSizes.control),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.controlBorder),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSizes.control),
          side: BorderSide(color: scheme.outlineVariant),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.controlBorder),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: brightness == Brightness.light
            ? Colors.white
            : AppColors.darkSurface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorder,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        titleTextStyle: text.titleSmall,
        subtitleTextStyle: text.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: brightness == Brightness.light
            ? AppColors.surfaceTint
            : AppColors.darkSurfaceHigh,
        side: BorderSide.none,
        labelStyle: text.labelMedium,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brightness == Brightness.light
            ? AppColors.ink
            : AppColors.darkSurfaceHigh,
        contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: brightness == Brightness.light
            ? Colors.white
            : AppColors.darkSurfaceHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.primaryContainer,
      ),
      iconTheme: IconThemeData(
        color: scheme.onSurfaceVariant,
        size: AppSizes.iconLarge,
      ),
    );
  }

  /// تدرّج نصي واحد لكل الشاشات: أحجام متسقة وأوزان واضحة.
  static TextTheme _textTheme(ColorScheme scheme) {
    final base = ThemeData(
      brightness: scheme.brightness,
      fontFamily: fontFamily,
    ).textTheme;
    return base
        .copyWith(
          displaySmall: base.displaySmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          headlineSmall: base.headlineSmall?.copyWith(
            fontSize: AppText.screenTitle,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
          titleLarge: base.titleLarge?.copyWith(
            fontSize: AppText.screenTitle,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
          titleMedium: base.titleMedium?.copyWith(
            fontSize: AppText.sectionTitle,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
          titleSmall: base.titleSmall?.copyWith(
            fontSize: AppText.body,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
          bodyLarge: base.bodyLarge?.copyWith(
            fontSize: AppText.body,
            height: 1.5,
          ),
          bodyMedium: base.bodyMedium?.copyWith(
            fontSize: AppText.body,
            height: 1.5,
          ),
          bodySmall: base.bodySmall?.copyWith(
            fontSize: AppText.secondary,
            height: 1.45,
          ),
          labelLarge: base.labelLarge?.copyWith(
            fontSize: AppText.body,
            fontWeight: FontWeight.w600,
          ),
          labelMedium: base.labelMedium?.copyWith(
            fontSize: AppText.secondary,
            fontWeight: FontWeight.w600,
          ),
        )
        .apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
          fontFamily: fontFamily,
        );
  }
}
