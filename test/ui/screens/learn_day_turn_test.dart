import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:thiruppugazh/data/models/song_model.dart';
import 'package:thiruppugazh/providers/learning_provider.dart';
import 'package:thiruppugazh/ui/screens/main_wrapper.dart';
import 'package:thiruppugazh/l10n/app_localizations.dart';

import '../../support/fake_song_repo.dart';
import '../../support/learning_fixtures.dart';
import '../../support/shell_harness.dart';

class _Repo extends FakeSongRepo {
  @override
  Future<List<Song>> getSongsByIds(List<int> ids) async => [
    for (final id in ids) learningSong(id: id),
  ];
}

void main() {
  testWidgets('a Learn card left open shows the new day when it turns at 3', (
    tester,
  ) async {
    final justBefore = DateTime(2027, 1, 11, 2, 59);
    var now = justBefore;
    await pumpShell(tester, phonePortrait, repo: _Repo(), clock: () => now);
    final shell = tester.element(find.byType(MainWrapper));
    await tester.tap(find.text(AppLocalizations.of(shell)!.learn).last);
    await settleShell(tester);

    // Two verses learned the evening before: nothing more until tomorrow.
    final learning = shell.read<LearningProvider>();
    now = DateTime(2027, 1, 10, 20);
    await learning.addVerses(1, 0, null);
    await learning.saveNewVerse(1, 0);
    await learning.saveNewVerse(1, 1);
    now = justBefore;
    await learning.reload();
    await settleShell(tester);
    expect(find.byKey(const ValueKey('learn_start')), findsNothing);

    now = DateTime(2027, 1, 11, 3, 0, 5);
    await tester.pump(const Duration(minutes: 2));
    await settleShell(tester);
    expect(find.byKey(const ValueKey('learn_start')), findsOneWidget);
  });
}
