import '../database/database_helper.dart';
import '../models/learning_models.dart';

/// Where the learning list and progress are kept. An interface so the learning
/// screens can be tested without a database.
abstract class LearningStore {
  Future<List<LearningSong>> songs();
  Future<List<VerseProgress>> progress();
  Future<void> addSong(LearningSong song);
  Future<void> updateSong(LearningSong song);
  Future<void> removeSong(int songId);
  Future<void> saveVerse(VerseProgress progress);
  Future<void> moveVerses(int songId, Map<int, int> moves);
  Future<int> countIntroducedOn(String dateKey);
}

class SqliteLearningStore implements LearningStore {
  final DatabaseHelper _db = DatabaseHelper();

  @override
  Future<List<LearningSong>> songs() => _db.getLearningSongs();

  @override
  Future<List<VerseProgress>> progress() => _db.getVerseProgress();

  @override
  Future<void> addSong(LearningSong song) =>
      _db.insertLearningSongIfAbsent(song);

  @override
  Future<void> updateSong(LearningSong song) => _db.updateLearningSong(song);

  @override
  Future<void> removeSong(int songId) => _db.deleteLearningSong(songId);

  @override
  Future<void> saveVerse(VerseProgress progress) =>
      _db.saveVerseProgress(progress);

  @override
  Future<void> moveVerses(int songId, Map<int, int> moves) =>
      _db.applyVerseMoves(songId, moves);

  @override
  Future<int> countIntroducedOn(String dateKey) =>
      _db.countVersesIntroducedOn(dateKey);
}
