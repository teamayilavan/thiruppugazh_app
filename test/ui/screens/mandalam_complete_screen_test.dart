import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/services/milestone_service.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/screens/mandalam_complete_screen.dart';

Widget _wrapped(MilestoneEvent milestone) {
  return MaterialApp(
    theme: lightTheme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MandalamCompleteScreen(milestone: milestone),
  );
}

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  testWidgets('shows the mandalam title, body, and a Continue button', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapped(MilestoneEvent.mandalam(1)));
    await tester.pumpAndSettle();

    expect(find.text(l10n.mandalamCompleteTitle(1)), findsOneWidget);
    expect(find.text(l10n.mandalamCompleteBody), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, l10n.milestoneContinueLabel),
      findsOneWidget,
    );
  });

  testWidgets('shows an optional Share action', (tester) async {
    await tester.pumpWidget(_wrapped(MilestoneEvent.mandalam(1)));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(OutlinedButton, l10n.share), findsOneWidget);
  });

  testWidgets(
    'the share text names a completed practice, never a raw day count '
    '(standing rule 3 -- never a score to compare)',
    (tester) async {
      // Guards against a future edit reintroducing "day 48 of 1334"-style
      // copy into the share text -- the whole point of rule 3 here.
      expect(l10n.mandalamCompleteShareText.contains('1334'), isFalse);
      expect(l10n.mandalamCompleteShareText.contains('/'), isFalse);
    },
  );

  testWidgets('tapping Continue pops the screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MandalamCompleteScreen(
                      milestone: MilestoneEvent.mandalam(1),
                    ),
                  ),
                ),
                child: const Text('open ceremony'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open ceremony'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.mandalamCompleteTitle(1)), findsOneWidget);

    await tester.tap(
      find.widgetWithText(FilledButton, l10n.milestoneContinueLabel),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.mandalamCompleteTitle(1)), findsNothing);
    expect(find.text('open ceremony'), findsOneWidget);
  });

  testWidgets('renders the mandalam number distinctly for a second mandalam', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapped(MilestoneEvent.mandalam(2)));
    await tester.pumpAndSettle();

    expect(find.text(l10n.mandalamCompleteTitle(2)), findsOneWidget);
    expect(find.text(l10n.mandalamCompleteTitle(1)), findsNothing);
  });
}
