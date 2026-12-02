import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/screens/contact_screen.dart';

Future<void> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: lightTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ContactScreen(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the email, the website and five social pages in order', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Contact'), findsOneWidget);
    expect(find.text('teamayilavan@gmail.com'), findsOneWidget);
    expect(find.text('Website'), findsOneWidget);
    expect(find.text('ayilavan.org'), findsOneWidget);
    expect(find.text('Follow us'), findsOneWidget);
    final names = ['Threads', 'Instagram', 'Facebook', 'YouTube', 'X'];
    final tops = [
      for (final n in names)
        tester.getTopLeft(find.byKey(ValueKey('contact_$n'))).dy,
    ];
    for (var i = 1; i < tops.length; i++) {
      expect(tops[i], greaterThan(tops[i - 1]));
    }
  });

  test(
    'every page is a fixed https address (checked against ayilavan.org)',
    () {
      final urls = [
        ContactScreen.website.url,
        for (final l in ContactScreen.social) l.url,
      ].map((u) => u.toString()).toList();
      expect(urls, [
        'https://ayilavan.org',
        'https://www.threads.com/@teamayilavan',
        'https://www.instagram.com/teamayilavan',
        'https://www.facebook.com/profile.php?id=61576495169699',
        'https://www.youtube.com/@teamayilavan',
        'https://x.com/teamayilavan',
      ]);
    },
  );

  testWidgets('a page asks first, naming the site, and Cancel opens nothing', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.byKey(const ValueKey('contact_Instagram')));
    await tester.pumpAndSettle();
    expect(
      find.text('You are about to visit Instagram. Continue?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('the copy button copies the email', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pump(tester);
    await tester.tap(find.byTooltip('Copy email'));
    await tester.pump();
    expect(copied, 'teamayilavan@gmail.com');
    expect(find.text('Email copied'), findsOneWidget);
  });
}
