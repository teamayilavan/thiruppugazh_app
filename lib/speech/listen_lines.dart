import '../data/models/song_model.dart';
import '../utils/learning_verses.dart';

/// The lines to show for [song] in English letters while the Tamil is read,
/// one for each of its word-separated Tamil lines, or null when it has none
/// that match. The word-separated English is used where it is complete, else
/// the English lyrics.
List<String>? englishListenLines(Song song) {
  final count = song.mayuragiriLyricsSeparatedList.length;
  final split = song.mayuragiriEnglishLyricsSeparatedList;
  if (split.length == count && trustedWordSplit(song, english: true) != null) {
    return split;
  }
  final lyrics = song.englishLyricsList;
  return count > 0 && lyrics.length == count ? lyrics : null;
}
