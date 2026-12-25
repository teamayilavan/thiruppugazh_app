import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/mascot_provider.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/screens/credits_screen.dart';

void main() {
  for (final lang in ['en', 'ta']) {
    testWidgets('the makers of the voice are credited last, $lang', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => MascotProvider(),
          child: MaterialApp(
            locale: Locale(lang),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: lightTheme,
            home: const CreditsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(CreditsScreen)),
      )!;
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(
        top(l10n.creditIndicTtsTitle),
        greaterThan(top(l10n.murugaDevoteesCredit)),
      );
      expect(top(l10n.creditKuyilTitle), greaterThan(top(l10n.creditIndicTts)));
      expect(find.textContaining('CC BY 4.0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
