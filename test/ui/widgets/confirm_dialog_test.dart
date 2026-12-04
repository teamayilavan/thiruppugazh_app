import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/widgets/confirm_dialog.dart';

Future<bool?> Function() _pump(
  WidgetTester tester, {
  bool destructive = false,
}) {
  bool? result;
  late BuildContext ctx;
  return () async {
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            ctx = context;
            return const Scaffold();
          },
        ),
      ),
    );
    showConfirmDialog(
      ctx,
      title: 'Delete category',
      message: 'Delete "Monday"?',
      confirmLabel: 'Delete',
      destructive: destructive,
    ).then((v) => result = v);
    await tester.pumpAndSettle();
    return result;
  };
}

void main() {
  testWidgets('Cancel on the left, the named action filled on the right', (
    tester,
  ) async {
    await _pump(tester)();
    expect(find.text('Delete category'), findsOneWidget);
    expect(find.text('Delete "Monday"?'), findsOneWidget);
    final cancel = tester.getCenter(find.widgetWithText(TextButton, 'Cancel'));
    final action = tester.getCenter(
      find.byKey(const ValueKey('confirm_dialog_action')),
    );
    expect(cancel.dx, lessThan(action.dx));
    expect(find.widgetWithText(FilledButton, 'Delete'), findsOneWidget);
    expect(find.text('Yes'), findsNothing);
  });

  testWidgets('the action resolves true, Cancel false', (tester) async {
    bool? result;
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            ctx = context;
            return const Scaffold();
          },
        ),
      ),
    );
    Future<void> open() async {
      showConfirmDialog(
        ctx,
        title: 'Open link?',
        message: 'You are about to visit youtube.com. Continue?',
        confirmLabel: 'Open',
      ).then((v) => result = v);
      await tester.pumpAndSettle();
    }

    await open();
    await tester.tap(find.byKey(const ValueKey('confirm_dialog_action')));
    await tester.pumpAndSettle();
    expect(result, isTrue);

    await open();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('a delete fills the button with the readable deep red', (
    tester,
  ) async {
    await _pump(tester, destructive: true)();
    final button = tester.widget<FilledButton>(
      find.byKey(const ValueKey('confirm_dialog_action')),
    );
    expect(
      button.style!.backgroundColor!.resolve(<WidgetState>{}),
      AppColors.destructiveFill,
    );
  });
}
