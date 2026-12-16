import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/mascot_provider.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/screens/contact_screen.dart';
import 'package:thiruppugazh/ui/screens/credits_screen.dart';
import 'package:thiruppugazh/ui/widgets/mascot_face.dart';

Future<MascotProvider> _provider(bool on) async {
  SharedPreferences.setMockInitialValues({'show_mascot': on});
  final p = MascotProvider();
  await p.ready;
  return p;
}

Widget _host(MascotProvider p, Widget home) => ChangeNotifierProvider.value(
  value: p,
  child: MaterialApp(
    theme: lightTheme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

void main() {
  for (final (name, page) in [
    ('Credits', const CreditsScreen()),
    ('Contact', const ContactScreen()),
  ]) {
    testWidgets('$name opens with the peacock on top', (tester) async {
      tester.view.physicalSize = const Size(400, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final p = await _provider(true);
      await tester.pumpWidget(_host(p, page));
      expect(find.byType(MascotFace), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      // He is above everything else on the page.
      final top = tester.getTopLeft(find.byType(MascotFace)).dy;
      final firstText = tester.getTopLeft(find.byType(Text).first).dy;
      expect(top, lessThan(firstText + 1));
    });

    testWidgets('$name shows no peacock when he is hidden', (tester) async {
      tester.view.physicalSize = const Size(400, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final p = await _provider(false);
      await tester.pumpWidget(_host(p, page));
      expect(find.byType(Image), findsNothing);
    });
  }

  testWidgets('padding is added only while the peacock is shown', (
    tester,
  ) async {
    final on = await _provider(true);
    await tester.pumpWidget(
      _host(
        on,
        const MascotFace(Mascot.calm, padding: EdgeInsets.only(top: 40)),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(MascotFace),
        matching: find.byType(Padding),
      ),
      findsWidgets,
    );
    await on.setEnabled(false);
    await tester.pump();
    expect(find.byType(Padding), findsNothing);
  });
}
