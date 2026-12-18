import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/core/theme/app_theme.dart';

/// نسبة تباين WCAG بين لونين (1..21).
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  for (final entry in {
    'فاتح': AppTheme.light(),
    'غامق': AppTheme.dark(),
  }.entries) {
    final name = entry.key;
    final theme = entry.value;
    final scheme = theme.colorScheme;
    final status = theme.brightness == Brightness.light
        ? AppStatusColors.light
        : AppStatusColors.dark;

    final textPairs = <String, List<Color>>{
      'onSurface/surface': [scheme.onSurface, scheme.surface],
      'onSurface/canvas': [scheme.onSurface, theme.scaffoldBackgroundColor],
      'onSurfaceVariant/surface': [scheme.onSurfaceVariant, scheme.surface],
      'onPrimary/primary': [scheme.onPrimary, scheme.primary],
      'onPrimaryContainer/primaryContainer': [
        scheme.onPrimaryContainer,
        scheme.primaryContainer,
      ],
      'onError/error': [scheme.onError, scheme.error],
      'onSuccess/success': [status.onSuccess, status.success],
      'onWarning/warning': [status.onWarning, status.warning],
    };

    textPairs.forEach((label, colors) {
      test('تباين $name: $label يحقق AA للنص', () {
        final ratio = contrastRatio(colors[0], colors[1]);
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason: '$name $label = ${ratio.toStringAsFixed(2)}:1',
        );
      });
    });

    test('تباين $name: حدود وعناصر الواجهة تحقق 3:1', () {
      final ratio = contrastRatio(scheme.outline, scheme.surface);
      expect(
        ratio,
        greaterThanOrEqualTo(3.0),
        reason: '$name outline = ${ratio.toStringAsFixed(2)}:1',
      );
    });

    test('تباين $name: نص الشريط السفلي والأزرار', () {
      final onNav = scheme.onSurface;
      final navBackground = theme.navigationBarTheme.backgroundColor!;
      expect(
        contrastRatio(onNav, navBackground),
        greaterThanOrEqualTo(4.5),
        reason: '$name navigation bar',
      );
    });
  }

  test('الهوية: أزرق طبي وخط Noto Sans Arabic في الوضعين', () {
    expect(AppTheme.light().colorScheme.primary, AppColors.brand);
    expect(
      AppTheme.light().textTheme.bodyMedium?.fontFamily,
      'NotoSansArabic',
    );
    expect(AppTheme.dark().textTheme.bodyMedium?.fontFamily, 'NotoSansArabic');
    expect(AppTheme.light().brightness, Brightness.light);
    expect(AppTheme.dark().brightness, Brightness.dark);
    // الدارك أسطح مزرّقة لا سوداء صافية.
    expect(AppTheme.dark().colorScheme.surface, isNot(Colors.black));
    expect(
      AppTheme.dark().scaffoldBackgroundColor.computeLuminance(),
      greaterThan(0.0),
    );
  });
}
