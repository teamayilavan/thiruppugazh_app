import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:thiruppugazh/constants/app_constants.dart';
import 'package:thiruppugazh/data/database/database_helper.dart';
import 'package:thiruppugazh/data/database/database_schema.dart';
import 'package:thiruppugazh/data/models/learning_models.dart';

import '../support/test_db.dart';

LearningSong song({int id = 1, int first = 0, bool paused = false}) =>
    LearningSong(
      songId: id,
      addedAt: DateTime(2027, 1, 1),
      firstVerse: first,
      paused: paused,
    );

VerseProgress verse(int index, {int box = 1, DateTime? reviewed}) =>
    VerseProgress(
      songId: 1,
      verseIndex: index,
      verseHash: 'h$index',
      box: box,
      dueOn: '2027-01-02',
      introducedAt: DateTime(2027, 1, 1, 7),
      lastReviewedAt: reviewed,
    );

void main() {
  final helper = DatabaseHelper();

  test('a 1.9 database gains the learning tables and keeps its rows', () async {
    final db = await openTestDatabase();
    expect(await db.getVersion(), AppConstants.dbVersion);
    expect(await db.query('songs'), hasLength(3));
    expect(await helper.getLearningSongs(), isEmpty);
    expect(await helper.getVerseProgress(), isEmpty);
    // Running the migration again changes nothing.
    await helper.insertLearningSongIfAbsent(song());
    await DatabaseSchema.migrateToV7(db);
    expect(await helper.getLearningSongs(), hasLength(1));
  });

  test('a failed migration does not stop the database opening', () async {
    final db = await openTestDatabase();
    await db.execute('DROP TABLE verse_progress');
    await db.execute('DROP TABLE learning_songs');
    await db.execute('CREATE VIEW learning_songs AS SELECT 1');
    await DatabaseSchema.migrateToV7(db);
    expect(await db.query('songs'), hasLength(3));
  });

  test('adding a song twice keeps what is there', () async {
    await openTestDatabase();
    expect(await helper.insertLearningSongIfAbsent(song()), isTrue);
    await helper.saveVerseProgress(verse(0));
    expect(await helper.insertLearningSongIfAbsent(song(first: 4)), isFalse);
    expect((await helper.getLearningSongs()).single.firstVerse, 0);
    expect(await helper.getVerseProgress(), hasLength(1));
  });

  test('updating a song keeps its progress; removing it deletes it', () async {
    await openTestDatabase();
    await helper.insertLearningSongIfAbsent(song());
    await helper.saveVerseProgress(verse(0));
    await helper.updateLearningSong(song(paused: true));
    expect((await helper.getLearningSongs()).single.paused, isTrue);
    expect(await helper.getVerseProgress(), hasLength(1));
    await helper.deleteLearningSong(1);
    expect(await helper.getVerseProgress(), isEmpty);
  });

  test('progress is saved over, and needs a learning song', () async {
    await openTestDatabase();
    await expectLater(helper.saveVerseProgress(verse(0)), throwsException);
    await helper.insertLearningSongIfAbsent(song());
    await helper.saveVerseProgress(verse(0));
    await helper.saveVerseProgress(verse(0, box: 3));
    expect((await helper.getVerseProgress(songId: 1)).single.box, 3);
  });

  test('an imported row wins only when it was practised later', () async {
    await openTestDatabase();
    await helper.insertLearningSongIfAbsent(song());
    Future<bool> import(VerseProgress p) => helper.runInTransaction(
      (txn) => helper.importVerseProgressIfNewer(p, executor: txn),
    );
    Future<int> box() async => (await helper.getVerseProgress()).single.box;
    final monday = DateTime(2027, 1, 4);

    expect(await import(verse(0, box: 2, reviewed: monday)), isTrue);
    for (final older in [
      verse(0, box: 5, reviewed: DateTime(2027, 1, 3)),
      verse(0, box: 5, reviewed: monday),
      verse(0, box: 5),
    ]) {
      expect(await import(older), isFalse);
    }
    expect(await box(), 2);
    expect(
      await import(verse(0, box: 4, reviewed: DateTime(2027, 1, 5))),
      isTrue,
    );
    expect(await box(), 4);
  });

  test('moving verses does not overwrite one with another', () async {
    await openTestDatabase();
    await helper.insertLearningSongIfAbsent(song());
    await helper.saveVerseProgress(verse(0, box: 2));
    await helper.saveVerseProgress(verse(1, box: 3));
    await helper.applyVerseMoves(1, {0: 1, 1: 2});
    expect(
      [for (final p in await helper.getVerseProgress()) (p.verseIndex, p.box)],
      [(1, 2), (2, 3)],
    );
  });

  test('a bad row is left out rather than breaking the list', () async {
    final db = await openTestDatabase();
    await helper.insertLearningSongIfAbsent(song());
    await helper.saveVerseProgress(verse(0));
    await db.update('verse_progress', {'box': 99});
    expect(await helper.getVerseProgress(), isEmpty);
  });

  test('counts verses introduced on a day and reports changes', () async {
    await openTestDatabase();
    var changes = 0;
    DatabaseHelper.onMutation = () => changes++;
    addTearDown(() => DatabaseHelper.onMutation = null);
    await helper.insertLearningSongIfAbsent(song());
    await helper.saveVerseProgress(verse(0));
    await helper.saveVerseProgress(verse(1));
    expect(changes, 3);
    expect(await helper.countVersesIntroducedOn('2027-01-01'), 2);
    expect(await helper.countVersesIntroducedOn('2027-01-02'), 0);
    // Past midnight is still the same learning day, up to 3.
    await helper.saveVerseProgress(
      VerseProgress(
        songId: 1,
        verseIndex: 2,
        verseHash: 'h2',
        box: 1,
        dueOn: '2027-01-03',
        introducedAt: DateTime(2027, 1, 2, 2, 30),
      ),
    );
    expect(await helper.countVersesIntroducedOn('2027-01-01'), 3);
    expect(await helper.countVersesIntroducedOn('2027-01-02'), 0);
  });
}
