import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:thiruppugazh/data/database/database_helper.dart';

/// Covers `DatabaseHelper.hasMilestone` / `recordMilestoneIfNew` (T6) --
/// the persistence half of milestone detection. `milestone_service_test.dart`
/// covers the pure detection logic; this file covers the "insert once,
/// never re-fire" guarantee at the actual `milestones` table.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync(
      'thiruppugazh_milestone_persistence_test_',
    );
  });

  tearDown(() async {
    DatabaseHelper().resetDatabaseForTesting();
    try {
      tempDir.deleteSync(recursive: true);
    } catch (_) {
      // Best-effort cleanup.
    }
  });

  group('DatabaseHelper.hasMilestone / recordMilestoneIfNew', () {
    test('hasMilestone is false for a key never recorded', () async {
      final db = await DatabaseHelper().openDatabaseAtPathForTesting(
        p.join(tempDir.path, 'never.db'),
      );
      DatabaseHelper().setDatabaseForTesting(db);

      expect(await DatabaseHelper().hasMilestone('songs_108'), isFalse);

      await db.close();
    });

    test(
      'recordMilestoneIfNew inserts the row and returns true the first time',
      () async {
        final db = await DatabaseHelper().openDatabaseAtPathForTesting(
          p.join(tempDir.path, 'first.db'),
        );
        DatabaseHelper().setDatabaseForTesting(db);

        final inserted = await DatabaseHelper().recordMilestoneIfNew(
          'songs_108',
          '2026-09-23',
        );
        expect(inserted, isTrue);
        expect(await DatabaseHelper().hasMilestone('songs_108'), isTrue);

        final rows = await db.query('milestones');
        expect(rows, hasLength(1));
        expect(rows.single['key'], 'songs_108');
        expect(rows.single['achieved_on'], '2026-09-23');

        await db.close();
      },
    );

    test(
      'a second recordMilestoneIfNew call for the same key is a silent '
      'no-op that returns false and does not overwrite achieved_on',
      () async {
        final db = await DatabaseHelper().openDatabaseAtPathForTesting(
          p.join(tempDir.path, 'duplicate.db'),
        );
        DatabaseHelper().setDatabaseForTesting(db);

        final first = await DatabaseHelper().recordMilestoneIfNew(
          'songs_108',
          '2026-09-23',
        );
        expect(first, isTrue);

        final second = await DatabaseHelper().recordMilestoneIfNew(
          'songs_108',
          '2099-01-01',
        );
        expect(second, isFalse);

        final rows = await db.query('milestones');
        expect(
          rows,
          hasLength(1),
          reason: 'duplicate insert must not create a second row',
        );
        expect(
          rows.single['achieved_on'],
          '2026-09-23',
          reason:
              'the original achieved_on must survive -- unlike '
              'upsertMilestoneRow (backup/restore), this must never replace',
        );

        await db.close();
      },
    );

    test('distinct keys are recorded independently', () async {
      final db = await DatabaseHelper().openDatabaseAtPathForTesting(
        p.join(tempDir.path, 'distinct.db'),
      );
      DatabaseHelper().setDatabaseForTesting(db);

      expect(
        await DatabaseHelper().recordMilestoneIfNew('songs_6', '2026-09-23'),
        isTrue,
      );
      expect(
        await DatabaseHelper().recordMilestoneIfNew(
          'arupadai_pazhani',
          '2026-09-23',
        ),
        isTrue,
      );

      final rows = await db.query('milestones');
      expect(rows, hasLength(2));

      await db.close();
    });
  });
}
