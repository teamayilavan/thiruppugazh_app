import 'dart:convert';
import 'dart:io';

// ignore: depend_on_referenced_packages
import 'package:file_picker_platform_interface/file_picker_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';
import 'package:thiruppugazh/ui/screens/main_wrapper.dart';
import 'package:thiruppugazh/ui/screens/settings_screen.dart';

import '../../support/shell_harness.dart';
import '../../support/test_db.dart';

final class _File extends PlatformFile {
  _File(this._path);
  final String _path;

  @override
  Uri get uri => Uri.file(_path);

  @override
  String get name => 'backup.json';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Picker extends FilePickerPlatform {
  _Picker(this.path);
  final String path;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => _File(path);
}

/// Imports a backup from More and checks that the page is back afterwards,
/// with [pressBack] while the spinner shows.
Future<void> _import(
  WidgetTester tester,
  Size size, {
  bool pressBack = false,
}) async {
  await tester.runAsync(() => openTestDatabase());
  final dir = Directory.systemTemp.createTempSync('import');
  addTearDown(() => dir.deleteSync(recursive: true));
  final file = File('${dir.path}/backup.json')
    ..writeAsStringSync(
      jsonEncode({
        'version': 1,
        'favorites': [1, 2],
        'categories': <Object>[],
      }),
    );
  FilePickerPlatform.instance = _Picker(file.path);

  await pumpShell(tester, size);
  final l10n = AppLocalizations.of(tester.element(find.byType(MainWrapper)))!;
  await tester.tap(find.text(l10n.more).first);
  await settleShell(tester);
  final button = find.text(l10n.importData);
  await tester.scrollUntilVisible(
    button,
    200,
    scrollable: find
        .descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pump();
  final confirm = find.byKey(const ValueKey('confirm_dialog_action'));
  // The file is really read from disk, which takes as long as it takes.
  for (var i = 0; i < 40 && confirm.evaluate().isEmpty; i++) {
    await settleShell(tester);
  }
  await tester.tap(confirm);
  if (pressBack) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  }
  final done = find.text(l10n.importResultSuccess);
  for (var i = 0; i < 40 && done.evaluate().isEmpty; i++) {
    await settleShell(tester);
  }

  expect(find.byType(CircularProgressIndicator), findsNothing);
  expect(find.byType(SettingsScreen), findsOneWidget);
  expect(done, findsOneWidget);
}

void main() {
  testWidgets(
    'the spinner goes and the page stays after an import on a phone',
    (tester) => _import(tester, phonePortrait),
  );

  testWidgets(
    'and on a tablet, where each tab has its own pages',
    (tester) => _import(tester, tabletLandscape),
  );

  testWidgets(
    'Back during an import does not close the app\'s page',
    (tester) => _import(tester, phonePortrait, pressBack: true),
  );
}
