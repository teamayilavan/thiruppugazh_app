import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/providers/mascot_provider.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/screens/stickers_screen.dart';

const _channel = MethodChannel('org.ayilavan.thiruppugazh/stickers');

Future<AppLocalizations> _pump(
  WidgetTester tester, {
  bool added = false,
  Object? result = 'added',
  Locale locale = const Locale('en'),
  double width = 400,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_channel, (
    call,
  ) async {
    if (call.method == 'isAdded') return added;
    if (result is Exception) throw result;
    return result;
  });
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _channel,
      null,
    ),
  );
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => MascotProvider(),
      child: MaterialApp(
        theme: lightTheme,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const StickersScreen(),
      ),
    ),
  );
  // The pack list is read from the real asset bundle.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pumpAndSettle();
  return AppLocalizations.of(tester.element(find.byType(StickersScreen)))!;
}

final _button = find.byKey(const ValueKey('stickers_add'));

bool _enabled(WidgetTester tester) =>
    tester.widget<FilledButton>(_button).onPressed != null;

void main() {
  testWidgets('shows the stickers and the add button', (tester) async {
    final l10n = await _pump(tester);
    expect(find.text(l10n.addToWhatsApp), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
    expect(_enabled(tester), isTrue);
  });

  testWidgets('added: the button says so and is off', (tester) async {
    final l10n = await _pump(tester);
    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(find.text(l10n.stickersAdded), findsOneWidget);
    expect(_enabled(tester), isFalse);
  });

  testWidgets('already added when opened', (tester) async {
    final l10n = await _pump(tester, added: true);
    expect(find.text(l10n.stickersAdded), findsOneWidget);
    expect(_enabled(tester), isFalse);
  });

  testWidgets('cancelled: no message, button still on', (tester) async {
    final l10n = await _pump(tester, result: 'cancelled');
    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
    expect(find.text(l10n.addToWhatsApp), findsOneWidget);
    expect(_enabled(tester), isTrue);
  });

  testWidgets('no WhatsApp: says so', (tester) async {
    final l10n = await _pump(tester, result: 'noWhatsApp');
    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(find.text(l10n.stickersNoWhatsApp), findsOneWidget);
  });

  testWidgets('failed, or a platform error: a plain message', (tester) async {
    for (final result in ['failed', Exception('x')]) {
      final l10n = await _pump(tester, result: result);
      await tester.tap(_button);
      await tester.pumpAndSettle();
      expect(find.text(l10n.stickersFailed), findsOneWidget);
      expect(_enabled(tester), isTrue);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('fits a narrow phone in Tamil', (tester) async {
    await _pump(tester, locale: const Locale('ta'), width: 300);
    expect(tester.takeException(), isNull);
  });
}
