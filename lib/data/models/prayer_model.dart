/// One prayer: the lines of a song in which Arunagirinathar asks for
/// something. Read-only, bundled with the app (scripts/build_prayers.py).
class Prayer {
  const Prayer({
    required this.key,
    required this.songId,
    required this.title,
    required this.place,
    required this.lines,
    required this.word,
    required this.meaning,
    required this.firstVerse,
    required this.lastVerse,
  });

  factory Prayer.fromJson(Map<String, dynamic> json) => Prayer(
    key: json['key'] as String,
    songId: json['song'] as int,
    title: json['title'] as String,
    place: json['place'] as String,
    lines: List<String>.from(json['lines'] as List),
    word: json['word'] as String,
    meaning: json['meaning'] as String,
    firstVerse: json['first_verse'] as int,
    lastVerse: json['last_verse'] as int,
  );

  /// The song number, with a suffix for a song's second and later prayers.
  final String key;
  final int songId;
  final String title;
  final String place;

  /// Tamil, with the words separated.
  final List<String> lines;

  /// The word that asks.
  final String word;

  /// May be empty.
  final String meaning;

  /// The song's verses this prayer comes from (0-based, inclusive).
  final int firstVerse;
  final int lastVerse;
}
