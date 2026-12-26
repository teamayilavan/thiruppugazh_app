import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/widgets/note_sheet.dart';

void main() {
  late AppLocalizations l10n;

  Future<void> open(
    WidgetTester tester, {
    String text = '',
    required Future<void> Function(String) onSave,
  }) async {
    late BuildContext page;
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            page = context;
            return const Scaffold();
          },
        ),
      ),
    );
    l10n = AppLocalizations.of(page)!;
    showNoteSheet(page, initialText: text, onSave: onSave).ignore();
    await tester.pumpAndSettle();
  }

  final field = find.byType(TextField);

  testWidgets('Back asks before losing what was written', (tester) async {
    await open(tester, onSave: (_) async {});
    await tester.enterText(field, 'a reflection');
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(l10n.discardNoteTitle), findsOneWidget);

    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(find.text('a reflection'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('note_sheet_close')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.discardNote));
    await tester.pumpAndSettle();
    expect(field, findsNothing);
  });

  testWidgets('Back closes at once when nothing was changed', (tester) async {
    await open(tester, text: 'old note', onSave: (_) async {});
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(field, findsNothing);
  });

  testWidgets('a note that cannot be saved stays, with a message', (
    tester,
  ) async {
    var broken = true;
    final saved = <String>[];
    await open(
      tester,
      onSave: (text) async {
        if (broken) throw StateError('disk full');
        saved.add(text);
      },
    );
    await tester.enterText(field, ' a reflection ');
    await tester.pump();
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();
    expect(find.text(l10n.noteSaveFailed), findsOneWidget);
    expect(find.text(' a reflection '), findsOneWidget);

    broken = false;
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();
    expect(saved, ['a reflection']);
    expect(field, findsNothing);
  });
}
