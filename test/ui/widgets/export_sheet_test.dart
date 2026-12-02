import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/services/backup_service.dart';
import 'package:thiruppugazh/theme/app_theme.dart';
import 'package:thiruppugazh/ui/widgets/export_sheet.dart';

Future<BuildContext> _pump(WidgetTester tester) async {
  late BuildContext ctx;
  await tester.pumpWidget(
    MaterialApp(
      theme: lightTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) {
            ctx = context;
            return const SizedBox.expand();
          },
        ),
      ),
    ),
  );
  return ctx;
}

Future<Map<String, dynamic>> _data() async => {
  'version': 1,
  'favorites': [3],
};

void main() {
  testWidgets('Export offers saving to a file and sending with an app', (
    tester,
  ) async {
    final ctx = await _pump(tester);
    ExportChoice? picked;
    showModalBottomSheet<ExportChoice>(
      context: ctx,
      builder: (_) => const ExportChoiceSheet(),
    ).then((v) => picked = v);
    await tester.pumpAndSettle();

    expect(find.text('Export'), findsOneWidget);
    expect(find.text('Save to a file'), findsOneWidget);
    expect(find.text('Send with another app'), findsOneWidget);

    await tester.tap(find.text('Save to a file'));
    await tester.pumpAndSettle();
    expect(picked, ExportChoice.saveToFile);
  });

  testWidgets('"Backup saved" only when the file was written', (tester) async {
    final ctx = await _pump(tester);
    String? name;
    Uint8List? written;
    await BackupService().exportToFile(
      ctx,
      buildJson: _data,
      saver: (fileName, bytes) async {
        name = fileName;
        written = bytes;
        return Uri.parse('content://downloads/1');
      },
    );
    await tester.pump();
    expect(find.text('Backup saved'), findsOneWidget);
    expect(name, matches(RegExp(r'^thiruppugazh_backup_\d{8}_\d{4}\.json$')));
    expect(jsonDecode(utf8.decode(written!)), {
      'version': 1,
      'favorites': [3],
    });
  });

  testWidgets('cancelling the Save to screen shows nothing', (tester) async {
    final ctx = await _pump(tester);
    await BackupService().exportToFile(
      ctx,
      buildJson: _data,
      saver: (_, _) async => null,
    );
    await tester.pump();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a failed save says so', (tester) async {
    final ctx = await _pump(tester);
    await BackupService().exportToFile(
      ctx,
      buildJson: _data,
      saver: (_, _) async => throw Exception('no space'),
    );
    await tester.pump();
    expect(find.text('Export failed. Please try again.'), findsOneWidget);
    expect(find.text('Backup saved'), findsNothing);
  });
}
