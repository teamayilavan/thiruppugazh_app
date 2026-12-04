import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/widgets/pill_toggle.dart';

Future<void> _pump(
  WidgetTester tester, {
  required bool weighted,
  ThemeData? theme,
}) async {
  int selected = 0;
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? lightTheme,
      home: Scaffold(
        body: SizedBox(
          width: 360,
          child: StatefulBuilder(
            builder: (context, setState) => PillToggle<int>(
              expand: true,
              weighted: weighted,
              options: const [
                PillOption(0, 'A much longer label'),
                PillOption(1, 'B'),
              ],
              selected: selected,
              onChanged: (v) => setState(() => selected = v),
            ),
          ),
        ),
      ),
    ),
  );
}

double _widthOf(WidgetTester tester, String label) => tester
    .getSize(
      find.ancestor(of: find.text(label), matching: find.byType(Expanded)),
    )
    .width;

void main() {
  testWidgets('expanded options share the width equally', (tester) async {
    await _pump(tester, weighted: false);
    expect(
      _widthOf(tester, 'A much longer label'),
      moreOrLessEquals(_widthOf(tester, 'B')),
    );
  });

  testWidgets('weighted options give a longer label more room', (tester) async {
    await _pump(tester, weighted: true);
    expect(
      _widthOf(tester, 'A much longer label'),
      greaterThan(_widthOf(tester, 'B') * 2),
    );
  });

  testWidgets('tapping an option selects it', (tester) async {
    await _pump(tester, weighted: true);
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('B')),
      isSemantics(isSelected: true, isButton: true),
    );
  });

  for (final (name, theme) in [('light', lightTheme), ('dark', darkTheme)]) {
    testWidgets('the selected pill is in the accent colour ($name)', (
      tester,
    ) async {
      await _pump(tester, weighted: false, theme: theme);
      final scheme = theme.colorScheme;
      final pill = tester.widget<AnimatedContainer>(
        find.ancestor(
          of: find.text('A much longer label'),
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect((pill.decoration! as BoxDecoration).color, scheme.primary);
      expect(
        tester.widget<Text>(find.text('A much longer label')).style?.color,
        scheme.onPrimary,
      );
      expect(
        tester.widget<Text>(find.text('B')).style?.color,
        scheme.onSurfaceVariant,
      );
    });
  }
}
