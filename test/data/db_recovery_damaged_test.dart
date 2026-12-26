import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:thiruppugazh/data/database/database_helper.dart';
import 'package:thiruppugazh/providers/auto_backup_status_provider.dart';
import 'package:thiruppugazh/services/auto_backup_service.dart';

/// A database cut off part way (a lost write) cannot be rescued. The new one
/// must work, the damaged file must be kept, and the snapshot must restore.
///
/// Desktop SQLite never deletes a corrupt file, so this cannot show the Android
/// failure where attaching the damaged file wiped the new database; that was
/// reproduced on the emulator by truncating the database.
void main() {
  test('a cut-off database is replaced and the snapshot restored', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = Directory.systemTemp.createTempSync('recover_damaged');
    await databaseFactoryFfi.setDatabasesPath(dir.path);

    final file = File('${dir.path}/thiruppugazh.db')
      ..writeAsBytesSync(
        File('assets/thiruppugazh.db').readAsBytesSync().sublist(0, 8388608),
      );
    final backups = Directory('${dir.path}/auto_backup')..createSync();
    File('${backups.path}/thiruppugazh_auto_backup.json').writeAsStringSync(
      jsonEncode({
        'version': 1,
        'favorites': [7],
        'categories': [],
        'notes': [
          {
            'song_id': 7,
            'content': 'saved note',
            'created_at': '2026-10-01T00:00:00.000',
            'updated_at': '2026-10-02T00:00:00.000',
          },
        ],
        'highlights': [],
        'links': [],
      }),
    );

    final helper = DatabaseHelper();
    final db = await helper.database;

    expect(helper.wasRecovered, isTrue);
    expect(helper.userDataRescued, isFalse);
    expect(await helper.getSongsCount(), greaterThan(1000));
    final kept = dir.listSync().where((e) => e.path.contains('.corrupt-'));
    expect((kept.single as File).lengthSync(), 8388608);
    expect(file.existsSync(), isTrue);

    await AutoBackupService(
      statusProvider: AutoBackupStatusProvider(),
      backupDirectory: backups,
      attemptedMarkerDirectory: dir,
    ).maybeRestore(isFreshDatabase: true, databaseWasRecovered: true);
    expect((await helper.getNoteForSong(7))!.content, 'saved note');

    await db.close();
    DatabaseHelper.resetForTesting();
    dir.deleteSync(recursive: true);
  });
}
