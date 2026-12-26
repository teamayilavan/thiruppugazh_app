import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart' show DatabaseExecutor;
import '../data/database/database_helper.dart';
import '../data/models/category_model.dart';
import '../data/repositories/song_repository.dart';
import '../data/models/highlight_model.dart';
import '../data/models/link_model.dart';
import '../data/models/learning_models.dart';
import '../data/models/note_model.dart';
import '../data/models/song_model.dart';
import '../l10n/app_localizations.dart';
import '../constants/app_constants.dart';
import '../utils/app_logger.dart';
import '../utils/highlight_lines.dart';
import '../utils/link_utils.dart';
import '../ui/widgets/confirm_dialog.dart';

/// The only backup format version this app understands. A backup written
/// by a future app version with a higher `version` would otherwise be
/// silently mis-imported (or vice versa for an older one); this makes
/// that loud instead.
const int supportedBackupVersion = 1;

/// Validates the `version` field of a parsed backup map and returns it.
/// Throws [FormatException] if it's missing or not [supportedBackupVersion].
int validateBackupVersion(Map<String, dynamic> map) {
  final version = map['version'];
  if (version is! int) {
    throw const FormatException('Backup is missing a version number');
  }
  if (version != supportedBackupVersion) {
    throw FormatException(
      'Unsupported backup version $version -- this app version only '
      'understands version $supportedBackupVersion backups',
    );
  }
  return version;
}

/// Returns the subset of [requested] that's present in [existingIds],
/// preserving order. Used to skip backup entries that reference a song no
/// longer in this install instead of letting a foreign-key violation abort
/// the whole import.
List<int> filterExistingIds(List<int> requested, Set<int> existingIds) {
  return requested.where(existingIds.contains).toList();
}

/// Returns a copy of a backed-up note/highlight row with its `id` removed,
/// so the importing database assigns a fresh autoincrement id instead of
/// reusing the source device's -- which could collide with an existing
/// local row and (inside the import transaction) roll back the whole
/// import. Everything else, including `song_id`, is preserved.
Map<String, dynamic> withoutRowId(Map<dynamic, dynamic> row) {
  return {
    for (final entry in row.entries)
      if (entry.key != 'id') entry.key as String: entry.value,
  };
}

/// Runs [parse], returning null if the row is malformed (wrong types, missing
/// fields, an unparseable date). Lets one bad row be skipped and counted
/// instead of aborting the whole import.
T? _tryParse<T>(T Function() parse) {
  try {
    return parse();
  } catch (_) {
    return null;
  }
}

/// Summary of what a call to [BackupService.applyImport] actually did,
/// so the caller can tell the user "imported 40 of 42 favorites" instead
/// of a bare "done".
class ImportResult {
  const ImportResult({
    required this.favoritesImported,
    required this.favoritesSkipped,
    required this.categoriesImported,
    required this.categorySongsImported,
    required this.categorySongsSkipped,
    required this.notesImported,
    required this.notesSkipped,
    required this.highlightsImported,
    required this.highlightsSkipped,
    this.linksImported = 0,
    this.linksSkipped = 0,
    this.learningSongsImported = 0,
    this.learningSongsSkipped = 0,
    this.versesImported = 0,
    this.versesSkipped = 0,
  });

  final int favoritesImported;
  final int favoritesSkipped;
  final int categoriesImported;
  final int categorySongsImported;
  final int categorySongsSkipped;
  final int notesImported;
  final int notesSkipped;
  final int highlightsImported;
  final int highlightsSkipped;
  final int linksImported;
  final int linksSkipped;
  final int learningSongsImported;
  final int learningSongsSkipped;
  final int versesImported;
  final int versesSkipped;

  int get totalSkipped =>
      learningSongsSkipped +
      versesSkipped +
      favoritesSkipped +
      categorySongsSkipped +
      notesSkipped +
      highlightsSkipped +
      linksSkipped;
  int get totalImported =>
      learningSongsImported +
      versesImported +
      favoritesImported +
      categorySongsImported +
      notesImported +
      highlightsImported +
      linksImported;
}

/// What's inside a backup file, computed after parsing but before writing
/// anything -- shown to the user in the pre-import confirmation dialog so
/// picking the wrong (or an old) file is visible before it overwrites data.
class BackupPreview {
  const BackupPreview({
    required this.favorites,
    required this.categories,
    required this.notes,
    required this.highlights,
    required this.exportedAt,
    required this.rawMap,
    this.links = 0,
    this.learningSongs = 0,
  });

  final int favorites;
  final int categories;
  final int notes;
  final int highlights;
  final int links;
  final int learningSongs;
  final DateTime? exportedAt;
  final Map<String, dynamic> rawMap;
}

/// Saves [bytes] as a file the user names and places; resolves to where it
/// was saved, or null if the user cancelled.
typedef BackupFileSaver =
    Future<Uri?> Function(String fileName, Uint8List bytes);

/// Android's "Save to" screen (ACTION_CREATE_DOCUMENT via file_picker).
Future<Uri?> saveWithSystemPicker(String fileName, Uint8List bytes) =>
    FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: 'application/json',
    );

/// The import dialog's text: what [detail] says, with the [learning] line
/// put before its closing question.
String importConfirmationText(String detail, String? learning) {
  if (learning == null) return detail;
  final parts = detail.split('\n\n');
  parts.insert(parts.length - 1, learning);
  return parts.join('\n\n');
}

/// Merges a backup's highlights: each takes the place of the one already here
/// on the same line, wherever a lyric correction has moved that line since.
class _HighlightMerge {
  _HighlightMerge(this._db, this._txn);

  final DatabaseHelper _db;
  final DatabaseExecutor _txn;

  /// By song: the highlights here before the import, and its lyrics.
  final Map<int, List<Highlight>> _here = {};
  final Map<int, Song> _songs = {};
  final Set<(int, int, String)> _added = {};

  Future<void> add(Highlight incoming) async {
    final id = incoming.songId;
    // The same mark twice in one backup.
    if (!_added.add((id, incoming.verseIndex, incoming.textContent))) return;
    final here = _here[id] ??= await _db.getHighlightsForSong(
      id,
      executor: _txn,
    );
    if (here.isNotEmpty) {
      final song = _songs[id] ??= (await _db.getSongsByIds([
        id,
      ], executor: _txn)).single;
      int line(Highlight h) =>
          highlightLine(h, song.lyricsList, song.englishLyricsList);
      final same = here
          .where(
            (h) =>
                h.verseIndex == incoming.verseIndex &&
                h.textContent == incoming.textContent,
          )
          .toList();
      final replaced = same.isNotEmpty
          ? same
          : here.where((h) => line(h) == line(incoming)).toList();
      for (final h in replaced) {
        await _db.removeHighlight(h.id!, executor: _txn);
        here.remove(h);
      }
    }
    await _db.addHighlight(incoming, executor: _txn);
  }
}

class BackupService {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  /// Gathers favorites, categories, notes, highlights, and links into the backup
  /// JSON shape. Pure data-gathering, no file I/O or UI -- shared by the
  /// manual share-sheet export and the silent auto-backup writer, so both
  /// paths produce byte-identical output for the same data.
  Future<Map<String, dynamic>> buildBackupJson() async {
    final favoriteIds = await _dbHelper.getFavoriteSongIds();
    final categories = await _dbHelper.getCategoriesWithSongCounts();
    final songCategories = await _dbHelper.getAllSongCategories();
    final notes = await _dbHelper.getAllNotes();
    final highlights = await _dbHelper.getAllHighlights();
    final links = await _dbHelper.getAllLinks();
    final learningSongs = await _dbHelper.getLearningSongs();
    final verseProgress = await _dbHelper.getVerseProgress();
    final learnedMarks = await _dbHelper.getLearnedMarks();
    final recitations = await _dbHelper.getSongRecitations();
    final prayerFavorites = await _dbHelper.getPrayerFavorites();

    final customCategories = categories.where((c) => c.id != 1).toList();

    return {
      'version': 1,
      'exported_at': DateTime.now().toIso8601String(),
      'app_name': 'Thiruppugazh',
      'favorites': favoriteIds,
      'categories': customCategories.map((c) {
        final songIds = songCategories
            .where((sc) => sc['category_id'] == c.id)
            .map((sc) => sc['song_id'])
            .toList();
        return {'name': c.name, 'songs': songIds};
      }).toList(),
      'notes': notes.map((n) => n.toMap()).toList(),
      'highlights': highlights.map((h) => h.toMap()).toList(),
      'links': links.map((l) => l.toMap()).toList(),
      'learning_songs': learningSongs.map((s) => s.toMap()).toList(),
      'verse_progress': verseProgress.map((p) => p.toMap()).toList(),
      'learned_marks': learnedMarks.map((m) => m.toMap()).toList(),
      'song_recitations': recitations.map((r) => r.toMap()).toList(),
      'prayer_favorites': prayerFavorites,
    };
  }

  /// Exports user data (Favorites, Categories, Notes, Highlights, Links) to a JSON file
  /// and prompts the user to share/save it.
  /// File name an export suggests, e.g. thiruppugazh_backup_20261202_2230.json.
  static String exportFileName(DateTime now) =>
      '$_exportFilePrefix${DateFormat('yyyyMMdd_HHmm').format(now)}.json';

  /// "Save to a file": writes the backup through Android's "Save to" screen
  /// (the system document picker: Downloads, phone storage, Drive...). No
  /// storage permission is needed, and no copy is left in the cache.
  /// "Backup saved" shows only when a file was actually written; cancelling
  /// shows nothing. [saver] and [buildJson] are for tests.
  Future<void> exportToFile(
    BuildContext context, {
    BackupFileSaver saver = saveWithSystemPicker,
    Future<Map<String, dynamic>> Function()? buildJson,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final exportMap = await (buildJson ?? buildBackupJson)();
      final bytes = Uint8List.fromList(utf8.encode(jsonEncode(exportMap)));
      final saved = await saver(exportFileName(DateTime.now()), bytes);
      if (saved != null) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.exportSaved)));
      }
    } catch (e, stackTrace) {
      AppLogger.error(
        'Export to file failed',
        error: e,
        stackTrace: stackTrace,
      );
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailedGeneric)));
    }
  }

  /// "Send with another app": the Android share sheet, as before. Android
  /// only reports which app was picked, not whether it saved or sent the
  /// file, so no success message is shown. The temporary copy is swept by
  /// [deleteStaleExports].
  Future<void> exportBySharing(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await deleteStaleExports();
      final exportMap = await buildBackupJson();
      final now = DateTime.now();
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/${exportFileName(now)}');
      await file.writeAsString(jsonEncode(exportMap));

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: l10n.backupShareSubject,
          text: l10n.backupShareText(DateFormat('yyyyMMdd_HHmm').format(now)),
        ),
      );
    } catch (e, stackTrace) {
      AppLogger.error('Export failed', error: e, stackTrace: stackTrace);
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailedGeneric)));
    }
  }

  static const String _exportFilePrefix = 'thiruppugazh_backup_';

  /// Deletes backup export files left in the cache directory by earlier
  /// exports. They hold all notes and links in plain text. They can't be
  /// removed right after sharing, because the receiving app may still be
  /// reading the file, so anything older than [minAge] is swept instead --
  /// at startup and before each new export.
  Future<void> deleteStaleExports({
    Directory? directory,
    Duration minAge = const Duration(hours: 1),
  }) async {
    try {
      final dir = directory ?? await getTemporaryDirectory();
      final cutoff = DateTime.now().subtract(minAge);
      await for (final entity in dir.list(followLinks: false)) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.last;
        if (!name.startsWith(_exportFilePrefix) || !name.endsWith('.json')) {
          continue;
        }
        if ((await entity.lastModified()).isBefore(cutoff)) {
          await entity.delete();
        }
      }
    } catch (e, stackTrace) {
      AppLogger.error(
        'Cleaning up old export files failed',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Picks a backup file, parses and validates it, and returns a preview
  /// of its contents -- or null if the user canceled or the file was
  /// invalid (in which case an error is already shown via [context]).
  Future<BackupPreview?> pickAndPreviewBackup(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final PlatformFile? picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (picked == null || picked.path == null) {
        return null;
      }

      final file = File(picked.path!);
      if (await file.length() > maxBackupFileBytes) {
        throw const FormatException('Backup file is unexpectedly large');
      }
      final content = await file.readAsString();
      final decoded = jsonDecode(content);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Backup must be a JSON object');
      }
      final Map<String, dynamic> importMap = decoded;
      validateBackupMap(importMap);

      final favIds = (importMap['favorites'] as List).whereType<int>();
      final cats = (importMap['categories'] as List);
      final notes = (importMap['notes'] as List?) ?? const [];
      final highlights = (importMap['highlights'] as List?) ?? const [];
      final links = (importMap['links'] as List?) ?? const [];
      final learning = (importMap['learning_songs'] as List?) ?? const [];
      final exportedAtRaw = importMap['exported_at'];

      return BackupPreview(
        favorites: favIds.length,
        categories: cats.length,
        notes: notes.length,
        highlights: highlights.length,
        links: links.length,
        learningSongs: learning.length,
        exportedAt: exportedAtRaw is String
            ? DateTime.tryParse(exportedAtRaw)
            : null,
        rawMap: importMap,
      );
    } on FormatException catch (e, stackTrace) {
      AppLogger.error('Import file invalid', error: e, stackTrace: stackTrace);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.importFileInvalid)));
      }
      return null;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Import file read failed',
        error: e,
        stackTrace: stackTrace,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.importFileReadError)));
      }
      return null;
    }
  }

  /// Picks a backup file, shows the user what's in it, and -- only if they
  /// confirm -- applies it inside a transaction and reports what happened.
  Future<void> importData(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    // The import writes to the database directly; telling the repository
    // afterwards makes open lists (Categories, Library, hearts) reload.
    SongRepository? repository;
    try {
      repository = Provider.of<SongRepository>(context, listen: false);
    } on ProviderNotFoundException {
      repository = null;
    }

    final preview = await pickAndPreviewBackup(context);
    if (preview == null) return;

    if (!context.mounted) return;
    final confirmed = await _showImportConfirmation(context, l10n, preview);
    if (confirmed != true) return;

    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    // The spinner covers the whole app, so it goes on the outer navigator (on
    // a tablet each tab has its own), and exactly this route is taken off
    // again, whatever else is open by then. Back does not close it: the
    // import cannot be stopped half-way.
    final navigator = Navigator.of(context, rootNavigator: true);
    final progress = DialogRoute<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
    );
    unawaited(navigator.push(progress));
    void closeProgress() {
      if (progress.isActive) navigator.removeRoute(progress);
    }

    try {
      final result = await applyImport(preview.rawMap, repository: repository);
      closeProgress();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            result.totalSkipped == 0
                ? l10n.importResultSuccess
                : l10n.importResultWithSkips(result.totalSkipped),
          ),
        ),
      );
    } catch (e, stackTrace) {
      AppLogger.error('Import failed', error: e, stackTrace: stackTrace);
      closeProgress();
      messenger.showSnackBar(SnackBar(content: Text(l10n.importFailedGeneric)));
    }
  }

  Future<bool?> _showImportConfirmation(
    BuildContext context,
    AppLocalizations l10n,
    BackupPreview preview,
  ) {
    final dateStr = preview.exportedAt != null
        ? DateFormat.yMMMd().format(preview.exportedAt!)
        : l10n.importUnknownDate;
    return showConfirmDialog(
      context,
      title: l10n.importConfirmationTitle,
      message: importConfirmationText(
        l10n.importConfirmationDetailedMessage(
          preview.favorites,
          preview.categories,
          preview.notes,
          preview.highlights,
          preview.links,
          dateStr,
        ),
        preview.learningSongs > 0
            ? l10n.importConfirmationLearning(preview.learningSongs)
            : null,
      ),
      confirmLabel: l10n.importData,
    );
  }

  /// Applies a parsed, already-validated backup [map] to the database
  /// inside a single transaction: either it all lands, or none of it does.
  /// Entries referencing a song ID no longer in this install are skipped
  /// (and counted) rather than left to trip the songs foreign-key
  /// constraint and abort the whole import. No [BuildContext] -- this is
  /// also called by the silent auto-restore path at startup.
  /// Applies a backup. On success, [repository] (when given) is told, so
  /// open lists reload.
  Future<ImportResult> applyImport(
    Map<String, dynamic> map, {
    SongRepository? repository,
  }) async {
    // Every row written fires the mutation hook; pause it for the import
    // and fire it once afterwards so the auto-backup is rewritten once.
    final hook = DatabaseHelper.onMutation;
    DatabaseHelper.onMutation = null;
    var succeeded = false;
    try {
      final result = await _applyImportInTransaction(map);
      succeeded = true;
      return result;
    } finally {
      DatabaseHelper.onMutation = hook;
      // A failed import rolled back: nothing changed, nothing to back up.
      if (succeeded) {
        hook?.call();
        repository?.refresh();
      }
    }
  }

  Future<ImportResult> _applyImportInTransaction(
    Map<String, dynamic> map,
  ) async {
    return _dbHelper.runInTransaction((txn) async {
      final validSongIds = await _dbHelper.getAllSongIds(executor: txn);

      final List<dynamic> favIdsRaw = map['favorites'] ?? [];
      final favIds = favIdsRaw.whereType<int>().toList();
      final favIdsToApply = filterExistingIds(favIds, validSongIds);
      for (final id in favIdsToApply) {
        await _dbHelper.toggleFavorite(id, true, executor: txn);
      }

      int categoriesImported = 0;
      int categorySongsImported = 0;
      int categorySongsSkipped = 0;
      final List<dynamic> cats = map['categories'] ?? [];
      for (final catMap in cats) {
        final String name = (catMap['name'] as String).trim();
        final List<dynamic> songsRaw = catMap['songs'] ?? [];
        final songs = songsRaw.whereType<int>().toList();

        // Same length rule as creating a category in the app; a hand-edited
        // backup can't smuggle in an empty or enormous name.
        if (name.length < AppConstants.categoryMinNameLength ||
            name.length > AppConstants.categoryMaxNameLength) {
          categorySongsSkipped += songs.length;
          continue;
        }

        Category? existingCat = await _dbHelper.getCategoryByName(
          name,
          executor: txn,
        );
        int catId;
        if (existingCat != null && existingCat.id != null) {
          catId = existingCat.id!;
        } else {
          catId = await _dbHelper.createCategory(name, executor: txn);
        }
        categoriesImported++;

        final songsToApply = filterExistingIds(songs, validSongIds);
        categorySongsSkipped += songs.length - songsToApply.length;
        for (final songId in songsToApply) {
          await _dbHelper.addSongToCategory(songId, catId, executor: txn);
          categorySongsImported++;
        }
      }

      int notesImported = 0;
      int notesSkipped = 0;
      final List<dynamic> notesList = map['notes'] ?? [];
      for (final noteMap in notesList) {
        // Drop the backup's id; saveNote merges by song_id, and a fresh
        // insert gets a locally assigned id.
        final Note? note = _tryParse(
          () => Note.fromMap(withoutRowId(noteMap as Map)),
        );
        if (note != null && validSongIds.contains(note.songId)) {
          await _dbHelper.saveNote(note, executor: txn);
          notesImported++;
        } else {
          notesSkipped++;
        }
      }

      int highlightsImported = 0;
      int highlightsSkipped = 0;
      final List<dynamic> highlightsList = map['highlights'] ?? [];
      final marks = _HighlightMerge(_dbHelper, txn);
      for (final hlMap in highlightsList) {
        final Highlight? hl = _tryParse(
          () => Highlight.fromMap(withoutRowId(hlMap as Map)),
        );
        if (hl != null && validSongIds.contains(hl.songId)) {
          await marks.add(hl);
          highlightsImported++;
        } else {
          highlightsSkipped++;
        }
      }

      final linksResult = await importLinks(
        map['links'] ?? [],
        validSongIds,
        executor: txn,
      );

      final learning = await _importLearning(map, validSongIds, txn);
      await _importLearnedMarks(map, validSongIds, txn);
      await _importRecitations(map, txn);
      await _importPrayerFavorites(map, txn);

      return ImportResult(
        learningSongsImported: learning.songs,
        learningSongsSkipped: learning.songsSkipped,
        versesImported: learning.verses,
        versesSkipped: learning.versesSkipped,
        favoritesImported: favIdsToApply.length,
        favoritesSkipped: favIds.length - favIdsToApply.length,
        categoriesImported: categoriesImported,
        categorySongsImported: categorySongsImported,
        categorySongsSkipped: categorySongsSkipped,
        notesImported: notesImported,
        notesSkipped: notesSkipped,
        highlightsImported: highlightsImported,
        highlightsSkipped: highlightsSkipped,
        linksImported: linksResult.imported,
        linksSkipped: linksResult.skipped,
      );
    });
  }

  /// Merges the backup's learning list and progress. A song already being
  /// learned keeps its range and pause; a verse keeps whichever practice is
  /// later. Rows that cannot be used are skipped and counted.
  Future<({int songs, int songsSkipped, int verses, int versesSkipped})>
  _importLearning(
    Map<String, dynamic> map,
    Set<int> validSongIds,
    DatabaseExecutor executor,
  ) async {
    var songs = 0, songsSkipped = 0, verses = 0, versesSkipped = 0;
    for (final row in (map['learning_songs'] as List?) ?? const []) {
      final song = _tryParse(() => LearningSong.fromMap(row as Map));
      if (song == null || !validSongIds.contains(song.songId)) {
        songsSkipped++;
        continue;
      }
      await _dbHelper.insertLearningSongIfAbsent(song, executor: executor);
      songs++;
    }
    final learning = {
      for (final s in await _dbHelper.getLearningSongs(executor: executor))
        s.songId,
    };
    final incoming = <VerseProgress>[];
    final texts = <(int, String), int>{};
    for (final row in (map['verse_progress'] as List?) ?? const []) {
      final progress = _tryParse(() => VerseProgress.fromMap(row as Map));
      if (progress == null || !learning.contains(progress.songId)) {
        versesSkipped++;
        continue;
      }
      incoming.add(progress);
      texts.update(
        (progress.songId, progress.verseHash),
        (n) => n + 1,
        ifAbsent: () => 1,
      );
    }
    for (final progress in incoming) {
      final taken = await _dbHelper.importVerseProgressIfNewer(
        progress,
        executor: executor,
        matchByText: texts[(progress.songId, progress.verseHash)] == 1,
      );
      // One already as recent here is neither taken nor skipped.
      if (taken) verses++;
    }
    return (
      songs: songs,
      songsSkipped: songsSkipped,
      verses: verses,
      versesSkipped: versesSkipped,
    );
  }

  /// Merges the backup's `learned_marks`; the earlier day wins. Bad rows and
  /// songs this install does not have are skipped. Not counted in the result:
  /// a mark is a quiet record, not something the learner added by hand.
  Future<void> _importLearnedMarks(
    Map<String, dynamic> map,
    Set<int> validSongIds,
    DatabaseExecutor executor,
  ) async {
    for (final row in (map['learned_marks'] as List?) ?? const []) {
      final mark = _tryParse(() => LearnedMark.fromMap(row as Map));
      if (mark == null || !validSongIds.contains(mark.songId)) continue;
      await _dbHelper.saveLearnedMarkIfEarlier(mark, executor: executor);
    }
  }

  /// Merges the backup's `song_recitations` for songs being learned; bad rows
  /// are skipped.
  Future<void> _importRecitations(
    Map<String, dynamic> map,
    DatabaseExecutor executor,
  ) async {
    final learning = {
      for (final s in await _dbHelper.getLearningSongs(executor: executor))
        s.songId,
    };
    for (final row in (map['song_recitations'] as List?) ?? const []) {
      final recitation = _tryParse(() => SongRecitation.fromMap(row as Map));
      if (recitation == null || !learning.contains(recitation.songId)) continue;
      await _dbHelper.importSongRecitation(recitation, executor: executor);
    }
  }

  /// Adds the backup's `prayer_favorites`; bad rows are skipped.
  Future<void> _importPrayerFavorites(
    Map<String, dynamic> map,
    DatabaseExecutor executor,
  ) async {
    for (final row in (map['prayer_favorites'] as List?) ?? const []) {
      if (row is! Map) continue;
      final key = row['prayer_key'];
      final createdAt = row['created_at'];
      if (key is! String || key.isEmpty) continue;
      await _dbHelper.setPrayerFavorite(
        key,
        true,
        createdAt: createdAt is String ? createdAt : null,
        executor: executor,
      );
    }
  }

  /// Merges the backup's `links` into the database. Malformed rows, rows for
  /// songs this install doesn't have, and rows whose URL isn't http(s) are
  /// skipped (and counted) rather than aborting the import -- the URL is
  /// re-validated because a hand-edited backup must not be able to smuggle in
  /// another scheme. A link the song already has counts as imported, not
  /// skipped, so re-importing a backup never duplicates links.
  @visibleForTesting
  Future<({int imported, int skipped})> importLinks(
    List<dynamic> linksList,
    Set<int> validSongIds, {
    required DatabaseExecutor executor,
  }) async {
    var imported = 0;
    var skipped = 0;
    for (final linkMap in linksList) {
      final SongLink? link = _tryParse(
        () => SongLink.fromMap(withoutRowId(linkMap as Map)),
      );
      if (link == null ||
          !validSongIds.contains(link.songId) ||
          !LinkUtils.isValidUrl(link.url)) {
        skipped++;
        continue;
      }
      await _dbHelper.addLinkIfAbsent(link, executor: executor);
      imported++;
    }
    return (imported: imported, skipped: skipped);
  }
}

/// Largest backup file the app will read. A real backup is a few KB to a few
/// hundred KB; this only stops a wrong or hostile file from exhausting memory.
const int maxBackupFileBytes = 5 * 1024 * 1024;

/// Largest number of entries accepted in any one list of a backup.
const int maxBackupListLength = 10000;

/// Learning rows are limited by the songs' verses (about 10,500), which is more
/// than the general list limit allows.
const int maxBackupLearningRows = 20000;

/// Most song entries allowed across all categories of one backup. A real
/// backup tops out near songs x categories (a few tens of thousands); this
/// stops a crafted file from stalling the import transaction.
const int maxBackupCategorySongs = 100000;

/// Validates the structure of a parsed backup map. Throws [FormatException]
/// if it can't be imported safely. Shared by the manual import and the
/// silent auto-restore, so both apply the same checks.
void validateBackupMap(Map<String, dynamic> map) {
  validateBackupVersion(map);

  for (final key in [
    'learning_songs',
    'verse_progress',
    'learned_marks',
    'song_recitations',
    'prayer_favorites',
  ]) {
    final list = map[key];
    if (list == null) continue;
    if (list is! List) throw FormatException('$key must be a list');
    if (list.length > maxBackupLearningRows) {
      throw FormatException('$key list is unexpectedly large');
    }
  }

  if (!map.containsKey('favorites') || !map.containsKey('categories')) {
    throw const FormatException('Missing required keys: favorites, categories');
  }

  final favorites = map['favorites'];
  if (favorites is! List) {
    throw const FormatException('favorites must be a list');
  }
  if (favorites.any((e) => e is! int)) {
    throw const FormatException('favorites must contain only integers');
  }
  if (favorites.length > maxBackupListLength) {
    throw const FormatException('favorites list is unexpectedly large');
  }

  final categories = map['categories'];
  if (categories is! List) {
    throw const FormatException('categories must be a list');
  }
  if (categories.length > maxBackupListLength) {
    throw const FormatException('categories list is unexpectedly large');
  }
  var categorySongTotal = 0;
  for (final cat in categories) {
    if (cat is! Map) {
      throw const FormatException('each category must be an object');
    }
    if (cat['name'] is! String) {
      throw const FormatException('category name must be a string');
    }
    final songs = cat['songs'];
    if (songs != null) {
      if (songs is! List) {
        throw const FormatException('category songs must be a list');
      }
      if (songs.any((e) => e is! int)) {
        throw const FormatException(
          'category songs must contain only integers',
        );
      }
      categorySongTotal += songs.length;
      if (categorySongTotal > maxBackupCategorySongs) {
        throw const FormatException('category songs are unexpectedly many');
      }
    }
  }

  final notes = map['notes'];
  if (notes != null && notes is! List) {
    throw const FormatException('notes must be a list');
  }
  if (notes is List && notes.length > maxBackupListLength) {
    throw const FormatException('notes list is unexpectedly large');
  }

  final highlights = map['highlights'];
  if (highlights != null && highlights is! List) {
    throw const FormatException('highlights must be a list');
  }
  if (highlights is List && highlights.length > maxBackupListLength) {
    throw const FormatException('highlights list is unexpectedly large');
  }

  final links = map['links'];
  if (links != null && links is! List) {
    throw const FormatException('links must be a list');
  }
  if (links is List && links.length > maxBackupListLength) {
    throw const FormatException('links list is unexpectedly large');
  }
}
