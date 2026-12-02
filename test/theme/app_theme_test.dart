import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/theme/app_theme.dart';

/// WCAG contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final (name, theme) in [('light', lightTheme), ('dark', darkTheme)]) {
    group('$name theme', () {
      final scheme = theme.colorScheme;
      final ext = theme.extension<AppColorExtension>()!;

      test('uses the v2 palette, with no Material fallbacks', () {
        expect(scheme.secondary, scheme.primary);
        expect(scheme.tertiary, scheme.primary);
        expect(scheme.secondaryContainer, ext.primarySoft);
        expect(scheme.outlineVariant, ext.line);
        expect(theme.dividerTheme.color, ext.line);
        expect(theme.scaffoldBackgroundColor, scheme.surface);
        expect(theme.navigationBarTheme.indicatorColor, ext.primarySoft);
        expect(theme.navigationRailTheme.indicatorColor, ext.primarySoft);
        expect(theme.tabBarTheme.indicatorColor, scheme.primary);
        expect(theme.filledButtonTheme.style, isNotNull);
        expect(theme.switchTheme.trackColor, isNotNull);
        expect(theme.sliderTheme.activeTrackColor, scheme.primary);
      });

      test('text reaches 4.5:1 on every surface it sits on', () {
        final surfaces = {
          'background': scheme.surface,
          'card': ext.card!,
          'container': ext.container!,
        };
        final texts = {
          'text': scheme.onSurface,
          'medium text': scheme.onSurfaceVariant,
          'muted text': ext.textMuted!,
          'heading': ext.textHigh!,
        };
        for (final s in surfaces.entries) {
          for (final t in texts.entries) {
            expect(
              contrast(t.value, s.value),
              greaterThanOrEqualTo(4.5),
              reason: '${t.key} on ${s.key}',
            );
          }
        }
        // Text on filled buttons, selected fills and verse highlights.
        expect(contrast(scheme.onPrimary, scheme.primary), greaterThan(4.5));
        expect(contrast(scheme.onSurface, ext.primarySoft!), greaterThan(4.5));
        expect(contrast(scheme.onSurface, ext.highlight!), greaterThan(4.5));
      });

      test('the colour extension interpolates every field', () {
        final other = (name == 'light' ? darkTheme : lightTheme)
            .extension<AppColorExtension>()!;
        final mid = ext.lerp(other, 0.5);
        expect(mid.line, isNot(ext.line));
        expect(mid.primarySoft, isNot(ext.primarySoft));
        expect(mid.highlight, isNot(ext.highlight));
        expect(ext.copyWith().highlight, ext.highlight);
      });
    });
  }
}
