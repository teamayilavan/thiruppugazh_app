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

      test('sheets, dialogs and menus sit a layer apart from cards', () {
        // The page colour, so the card-green groups inside a sheet and the
        // card-green list behind a menu stand out from it.
        expect(theme.bottomSheetTheme.backgroundColor, scheme.surface);
        expect(theme.bottomSheetTheme.modalBackgroundColor, scheme.surface);
        expect(theme.dialogTheme.backgroundColor, scheme.surface);
        expect(theme.popupMenuTheme.color, scheme.surface);
        expect(scheme.surface, isNot(ext.card));
        // The menu is outlined and lifted off the list.
        final menuShape = theme.popupMenuTheme.shape as RoundedRectangleBorder;
        expect(menuShape.side.color, ext.line);
        expect(theme.popupMenuTheme.elevation, greaterThan(0));
        // Dialog titles are heavier than body text.
        expect(theme.dialogTheme.titleTextStyle?.fontWeight, FontWeight.w600);
        // Text boxes are filled card green, so they read as the place to type.
        expect(theme.inputDecorationTheme.filled, isTrue);
        expect(theme.inputDecorationTheme.fillColor, ext.card);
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

      test('quiz right and wrong marks stand out on cards and the page', () {
        for (final surface in [ext.card!, scheme.surface]) {
          expect(contrast(ext.correct!, surface), greaterThanOrEqualTo(3));
          expect(contrast(ext.wrong!, surface), greaterThanOrEqualTo(3));
        }
        expect(ext.correct, isNot(ext.wrong));
        // The result panels, and the button on a wrong one.
        for (final (mark, soft) in [
          (ext.correct!, ext.correctSoft!),
          (ext.wrong!, ext.wrongSoft!),
        ]) {
          expect(contrast(mark, soft), greaterThanOrEqualTo(4.5));
          expect(contrast(scheme.onSurface, soft), greaterThanOrEqualTo(4.5));
        }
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
