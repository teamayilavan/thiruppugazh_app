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

/// How alike two verses must be for the word-split one to be shown beside the
/// lyric one. The word-split follows word boundaries and the lyrics the metre,
/// so they never match exactly; a split of the wrong song scores far lower.
const double _minSimilarity = 0.5;

/// The word-separated verses, or null when they cannot be matched to the lyric
/// verses one for one. With [english], the same for the English letters.
List<List<String>>? trustedWordSplit(Song song, {bool english = false}) {
  final lyrics = english ? matchingEnglishVerses(song) : learningVerses(song);
  if (lyrics == null) return null;
  final split = splitIntoVerses(
    english
        ? song.mayuragiriEnglishLyricsSeparatedList
        : song.mayuragiriLyricsSeparatedList,
    song.tuneList.length,
  );
  if (split.isEmpty || split.length != lyrics.length) return null;
  for (var i = 0; i < lyrics.length; i++) {
    if (split[i].length != lyrics[i].length ||
        _similarity(split[i], lyrics[i]) < _minSimilarity) {
      return null;
    }
  }
  return split;
}

/// Dice similarity of the two verses' adjacent letter pairs, Tamil or a to z.
double _similarity(List<String> a, List<String> b) {
  Map<String, int> pairs(List<String> lines) {
    final letters = String.fromCharCodes(
      lines.join().toLowerCase().runes.where(
        (r) => (r >= 0x0B80 && r <= 0x0BFF) || (r >= 0x61 && r <= 0x7A),
      ),
    );
    final counts = <String, int>{};
    for (var i = 0; i + 1 < letters.length; i++) {
      final pair = letters.substring(i, i + 2);
      counts[pair] = (counts[pair] ?? 0) + 1;
    }
    return counts;
  }

  final first = pairs(a);
  final second = pairs(b);
  final total =
      first.values.fold(0, (sum, n) => sum + n) +
      second.values.fold(0, (sum, n) => sum + n);
  if (total == 0) return 0;
  var shared = 0;
  first.forEach((pair, n) {
    final m = second[pair] ?? 0;
    shared += n < m ? n : m;
  });
  return 2 * shared / total;
}
