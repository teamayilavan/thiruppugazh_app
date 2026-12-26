import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/data/database/database_helper.dart';
import 'package:thiruppugazh/data/models/learning_models.dart';
import 'package:thiruppugazh/services/backup_service.dart';

import '../support/test_db.dart';

void main() {
  final helper = DatabaseHelper();
  final service = BackupService();

  Future<void> learn({int box = 3, int day = 5, int first = 0}) async {
    await helper.insertLearningSongIfAbsent(
      LearningSong(songId: 1, addedAt: DateTime(2027, 1, 1), firstVerse: first),
    );
    await helper.saveVerseProgress(
      VerseProgress(
        songId: 1,
        verseIndex: 0,
        verseHash: 'f1:00000000',
        box: box,
        dueOn: '2027-01-20',
        introducedAt: DateTime(2027, 1, 1),
        lastReviewedAt: DateTime(2027, 1, day),
        reviews: 2,
      ),
    );
  }

  Future<List<Object>> rows() async => [
    for (final s in await helper.getLearningSongs()) s.toMap(),
    for (final p in await helper.getVerseProgress()) p.toMap(),
  ];

  Map<String, dynamic> oldBackup() => {
    'version': 1,
    'favorites': <int>[],
    'categories': <Object>[],
    'notes': <Object>[],
    'highlights': <Object>[],
    'links': <Object>[],
  };

  test('learning data survives export, removal and import', () async {
    await openTestDatabase();
    await learn();
    final backup = await service.buildBackupJson();
    expect(backup['version'], 1);
    final before = await rows();
    await helper.deleteLearningSong(1);

    validateBackupMap(backup);
    final result = await service.applyImport(backup);
    expect(await rows(), before);
    expect((result.learningSongsImported, result.versesImported), (1, 1));

    final again = await service.applyImport(backup);
    expect(await rows(), before);
    // The verse is already as recent here, so none was taken, nor lost.
    expect((again.versesImported, again.versesSkipped), (0, 0));
  });

  test('a 1.9 backup leaves local learning alone', () async {
    await openTestDatabase();
    await learn();
    final before = await rows();
    validateBackupMap(oldBackup());
    await service.applyImport(oldBackup());
    expect(await rows(), before);
  });

  test('the latest practice wins and the local range is kept', () async {
    await openTestDatabase();
    await learn(box: 2, day: 3, first: 0);
    final older = await service.buildBackupJson();
    await helper.deleteLearningSong(1);
    await learn(box: 5, day: 9, first: 4);
    final newer = await service.buildBackupJson();

    await service.applyImport(older);
    expect((await helper.getVerseProgress()).single.box, 5);
    expect((await helper.getLearningSongs()).single.firstVerse, 4);

    await helper.deleteLearningSong(1);
    await learn(box: 2, day: 3, first: 0);
    await service.applyImport(newer);
    expect((await helper.getVerseProgress()).single.box, 5);
    expect((await helper.getLearningSongs()).single.firstVerse, 0);
  });

  test('bad and unknown rows are skipped and counted', () async {
    await openTestDatabase();
    await learn();
    final backup = await service.buildBackupJson();
    await helper.deleteLearningSong(1);
    final songRow = (backup['learning_songs'] as List).single as Map;
    final verseRow = (backup['verse_progress'] as List).single as Map;
    backup['learning_songs'] = [
      songRow,
      {...songRow, 'song_id': 999},
      {...songRow, 'first_verse': 'x'},
      'rubbish',
    ];
    backup['verse_progress'] = [
      verseRow,
      {...verseRow, 'box': 9},
      {...verseRow, 'due_on': 'soon'},
      {...verseRow, 'song_id': 2},
    ];

    final result = await service.applyImport(backup);
    expect((result.learningSongsImported, result.learningSongsSkipped), (1, 3));
    expect((result.versesImported, result.versesSkipped), (1, 3));
    expect(await rows(), hasLength(2));
  });

  test('an oversized or wrongly typed list is refused', () {
    for (final key in ['learning_songs', 'verse_progress']) {
      expect(
        () => validateBackupMap({...oldBackup(), key: 'no'}),
        throwsFormatException,
      );
      expect(
        () => validateBackupMap({
          ...oldBackup(),
          key: List.filled(maxBackupLearningRows + 1, <String, Object>{}),
        }),
        throwsFormatException,
      );
    }
  });

  VerseProgress row(int index, String hash, {int box = 3, int day = 5}) =>
      VerseProgress(
        songId: 1,
        verseIndex: index,
        verseHash: hash,
        box: box,
        dueOn: '2027-01-20',
        introducedAt: DateTime(2027, 1, 1),
        lastReviewedAt: DateTime(2027, 1, day),
        reviews: 2,
      );

  Future<List<(int, String, int)>> verses() async => [
    for (final p in await helper.getVerseProgress())
      (p.verseIndex, p.verseHash, p.box),
  ];

  Map<String, dynamic> backupOf(List<VerseProgress> rows) => {
    ...oldBackup(),
    'learning_songs': [
      LearningSong(songId: 1, addedAt: DateTime(2027, 1, 1)).toMap(),
    ],
    'verse_progress': [for (final r in rows) r.toMap()],
  };

  test('an older backup never replaces another verse at that place', () async {
    await openTestDatabase();
    await helper.insertLearningSongIfAbsent(
      LearningSong(songId: 1, addedAt: DateTime(2027, 1, 1)),
    );
    // Verse X moved to index 3 after a correction.
    await helper.saveVerseProgress(row(3, 'f1:aaaaaaaa', day: 2));
    await service.applyImport(backupOf([row(3, 'f1:bbbbbbbb', day: 9)]));
    expect(await verses(), [(3, 'f1:aaaaaaaa', 3)]);
  });

  test('progress follows its text to where the verse is now', () async {
    await openTestDatabase();
    await helper.insertLearningSongIfAbsent(
      LearningSong(songId: 1, addedAt: DateTime(2027, 1, 1)),
    );
    await helper.saveVerseProgress(row(3, 'f1:aaaaaaaa', day: 2));
    // The backup is from before the move, but practised later.
    await service.applyImport(
      backupOf([row(2, 'f1:aaaaaaaa', box: 5, day: 9)]),
    );
    expect(await verses(), [(3, 'f1:aaaaaaaa', 5)]);
  });

  test('repeated verses keep their own progress', () async {
    await openTestDatabase();
    await service.applyImport(
      backupOf([row(2, 'f1:cccccccc'), row(5, 'f1:cccccccc', box: 2)]),
    );
    expect(await verses(), [(2, 'f1:cccccccc', 3), (5, 'f1:cccccccc', 2)]);
  });
}
