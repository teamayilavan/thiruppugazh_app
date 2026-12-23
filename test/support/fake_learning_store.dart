import 'package:thiruppugazh/data/models/learning_models.dart';
import 'package:thiruppugazh/data/repositories/learning_store.dart';
import 'package:thiruppugazh/utils/local_date.dart';

/// The learning tables held in memory.
class FakeLearningStore implements LearningStore {
  final Map<int, LearningSong> learning = {};
  final Map<(int, int), VerseProgress> rows = {};
  final Map<(int, int, int), LearnedMark> learned = {};
  final Map<int, SongRecitation> recited = {};

  @override
  Future<List<LearningSong>> songs() async =>
      learning.values.toList()..sort((a, b) => a.addedAt.compareTo(b.addedAt));

  @override
  Future<List<VerseProgress>> progress() async =>
      rows.values.toList()
        ..sort((a, b) => a.verseIndex.compareTo(b.verseIndex));

  @override
  Future<void> addSong(LearningSong song) async =>
      learning.putIfAbsent(song.songId, () => song);

  @override
  Future<void> updateSong(LearningSong song) async =>
      learning[song.songId] = song;

  @override
  Future<void> removeSong(int songId) async {
    learning.remove(songId);
    rows.removeWhere((key, _) => key.$1 == songId);
    recited.remove(songId);
  }

  @override
  Future<List<SongRecitation>> recitations() async => recited.values.toList();

  @override
  Future<void> saveRecitation(
    SongRecitation r, {
    List<VerseProgress> verses = const [],
  }) async {
    for (final verse in verses) {
      await saveVerse(verse);
    }
    recited[r.songId] = r;
  }

  @override
  Future<void> saveVerse(VerseProgress p) async =>
      rows[(p.songId, p.verseIndex)] = p;

  @override
  Future<void> moveVerses(int songId, Map<int, int> moves) async {
    final moved = [for (final from in moves.keys) rows.remove((songId, from))!];
    for (final p in moved) {
      await saveVerse(p.copyWith(verseIndex: moves[p.verseIndex]));
    }
  }

  @override
  Future<List<LearnedMark>> marks() async => learned.values.toList();

  @override
  Future<void> saveMark(LearnedMark m) async =>
      learned.putIfAbsent((m.songId, m.firstVerse, m.lastVerse), () => m);

  @override
  Future<int> countIntroducedOn(String key) async =>
      rows.values.where((p) => learningDay(p.introducedAt) == key).length;
}
