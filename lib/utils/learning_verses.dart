import '../data/models/song_model.dart';
import 'verses.dart';

/// Songs whose Tamil text is damaged or incomplete. Remove an id once its text
/// has been corrected.
const Set<int> learningBlocklist = {179, 834, 985, 1305};

/// The verses a song is learned in: always the Tamil lyrics, grouped as the
/// song page groups them, whatever the lyrics-language setting shows.
List<List<String>> learningVerses(Song song) =>
    splitIntoVerses(song.lyricsList, song.tuneList.length);

bool isLearnable(Song song) =>
    !learningBlocklist.contains(song.id) && learningVerses(song).isNotEmpty;

/// The English verses to practise with, or null when they do not match the
/// Tamil verses line for line.
List<List<String>>? matchingEnglishVerses(Song song) {
  final tamil = learningVerses(song);
  final english = splitIntoVerses(song.englishLyricsList, song.tuneList.length);
  if (english.isEmpty || english.length != tamil.length) return null;
  for (var i = 0; i < tamil.length; i++) {
    if (english[i].length != tamil[i].length) return null;
  }
  return english;
}
