import '../data/models/song_model.dart';
import '../data/repositories/song_repository.dart';
import '../utils/quiz_questions.dart';

/// Below this many songs of their own, a quick round adds starter songs.
const int quickRoundMinSongs = 5;

/// The songs a quick round draws from: the devotee's favorites, the songs
/// they are learning and the songs they opened recently, playable ones only.
/// Topped up from [quizStarterSongIds] when there are too few. With [english],
/// only songs that can be asked in English, so a round keeps to one language.
Future<List<Song>> quickRoundPool({
  required SongRepository repository,
  required List<Song> learning,
  required List<int> recentIds,
  bool english = false,
}) async {
  bool fits(Song song) =>
      english ? isPlayableInEnglish(song) : isPlayable(song);
  final favorites = await repository.getFavoriteSongs();
  final recent = recentIds.isEmpty
      ? const <Song>[]
      : await repository.getSongsByIds(recentIds);
  final pool = <int, Song>{};
  for (final song in [...favorites, ...learning, ...recent]) {
    if (fits(song)) pool.putIfAbsent(song.id, () => song);
  }
  if (pool.length < quickRoundMinSongs) {
    final missing = [
      for (final id in quizStarterSongIds)
        if (!pool.containsKey(id)) id,
    ];
    final byId = {
      for (final s in await repository.getSongsByIds(missing)) s.id: s,
    };
    for (final id in missing) {
      if (pool.length >= quickRoundMinSongs) break;
      final song = byId[id];
      if (song != null && fits(song)) pool[id] = song;
    }
  }
  return pool.values.toList();
}
