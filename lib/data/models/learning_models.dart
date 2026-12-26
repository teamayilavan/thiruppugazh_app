import '../../utils/local_date.dart';

const int firstBox = 1;
const int lastBox = 6;

int _int(Map<dynamic, dynamic> map, String key, {int min = 0, int? max}) {
  final value = map[key];
  if (value is int && value >= min && (max == null || value <= max)) {
    return value;
  }
  throw FormatException('Bad $key', value);
}

DateTime _time(Map<dynamic, dynamic> map, String key) {
  final value = map[key];
  final time = value is String ? DateTime.tryParse(value) : null;
  if (time == null) throw FormatException('Bad $key', value);
  return time;
}

/// A song on the "songs I'm learning" list, with the verses chosen.
class LearningSong {
  const LearningSong({
    required this.songId,
    required this.addedAt,
    this.firstVerse = 0,
    this.lastVerse,
    this.paused = false,
  });

  /// Throws [FormatException] on a row that cannot be trusted.
  factory LearningSong.fromMap(Map<dynamic, dynamic> map) {
    final first = _int(map, 'first_verse');
    return LearningSong(
      songId: _int(map, 'song_id', min: 1),
      addedAt: _time(map, 'added_at'),
      firstVerse: first,
      lastVerse: map['last_verse'] == null
          ? null
          : _int(map, 'last_verse', min: first),
      paused: _int(map, 'paused', max: 1) == 1,
    );
  }

  final int songId;
  final DateTime addedAt;

  /// 0-based, inclusive. [lastVerse] null means to the end of the song.
  final int firstVerse;
  final int? lastVerse;
  final bool paused;

  Map<String, Object?> toMap() => {
    'song_id': songId,
    'added_at': addedAt.toIso8601String(),
    'first_verse': firstVerse,
    'last_verse': lastVerse,
    'paused': paused ? 1 : 0,
  };

  LearningSong copyWith({
    int? firstVerse,
    int? lastVerse,
    bool clearLastVerse = false,
    bool? paused,
  }) => LearningSong(
    songId: songId,
    addedAt: addedAt,
    firstVerse: firstVerse ?? this.firstVerse,
    lastVerse: clearLastVerse ? null : lastVerse ?? this.lastVerse,
    paused: paused ?? this.paused,
  );
}

/// What the learner has done with one verse of a song.
class VerseProgress {
  const VerseProgress({
    required this.songId,
    required this.verseIndex,
    required this.verseHash,
    required this.box,
    required this.dueOn,
    required this.introducedAt,
    this.lastReviewedAt,
    this.reviews = 0,
    this.lapses = 0,
  });

  /// Throws [FormatException] on a row that cannot be trusted.
  factory VerseProgress.fromMap(Map<dynamic, dynamic> map) {
    final hash = map['verse_hash'];
    final due = map['due_on'];
    if (hash is! String || hash.isEmpty) {
      throw FormatException('Bad verse_hash', hash);
    }
    if (!isValidDateKey(due)) throw FormatException('Bad due_on', due);
    return VerseProgress(
      songId: _int(map, 'song_id', min: 1),
      verseIndex: _int(map, 'verse_index'),
      verseHash: hash,
      box: _int(map, 'box', min: firstBox, max: lastBox),
      dueOn: due as String,
      introducedAt: _time(map, 'introduced_at'),
      lastReviewedAt: map['last_reviewed_at'] == null
          ? null
          : _time(map, 'last_reviewed_at'),
      reviews: _int(map, 'reviews'),
      lapses: _int(map, 'lapses'),
    );
  }

  final int songId;

  /// 0-based index into the song's Tamil verses.
  final int verseIndex;

  /// Fingerprint of the verse text last practised.
  final String verseHash;
  final int box;

  /// `YYYY-MM-DD`, local.
  final String dueOn;
  final DateTime introducedAt;
  final DateTime? lastReviewedAt;
  final int reviews;
  final int lapses;

  Map<String, Object?> toMap() => {
    'song_id': songId,
    'verse_index': verseIndex,
    'verse_hash': verseHash,
    'box': box,
    'due_on': dueOn,
    'introduced_at': introducedAt.toIso8601String(),
    'last_reviewed_at': lastReviewedAt?.toIso8601String(),
    'reviews': reviews,
    'lapses': lapses,
  };

  VerseProgress copyWith({
    int? verseIndex,
    String? verseHash,
    int? box,
    String? dueOn,
    DateTime? lastReviewedAt,
    int? reviews,
    int? lapses,
  }) => VerseProgress(
    songId: songId,
    verseIndex: verseIndex ?? this.verseIndex,
    verseHash: verseHash ?? this.verseHash,
    box: box ?? this.box,
    dueOn: dueOn ?? this.dueOn,
    introducedAt: introducedAt,
    lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
    reviews: reviews ?? this.reviews,
    lapses: lapses ?? this.lapses,
  );
}

/// The day a range of a song's verses first came to be held by heart.
class LearnedMark {
  const LearnedMark({
    required this.songId,
    required this.firstVerse,
    required this.lastVerse,
    required this.reachedOn,
  });

  /// Throws [FormatException] on a row that cannot be trusted.
  factory LearnedMark.fromMap(Map<dynamic, dynamic> map) {
    final first = _int(map, 'first_verse');
    final on = map['reached_on'];
    if (!isValidDateKey(on)) throw FormatException('Bad reached_on', on);
    return LearnedMark(
      songId: _int(map, 'song_id', min: 1),
      firstVerse: first,
      lastVerse: _int(map, 'last_verse', min: first),
      reachedOn: on as String,
    );
  }

  final int songId;
  final int firstVerse;
  final int lastVerse;

  /// A `yyyy-MM-dd` day.
  final String reachedOn;

  Map<String, Object?> toMap() => {
    'song_id': songId,
    'first_verse': firstVerse,
    'last_verse': lastVerse,
    'reached_on': reachedOn,
  };
}

/// What the learner has done with reciting a whole song from memory.
class SongRecitation {
  const SongRecitation({
    required this.songId,
    required this.box,
    required this.dueOn,
    this.passedOn,
    this.lastReviewedAt,
    this.reviews = 0,
    this.lapses = 0,
  });

  /// Throws [FormatException] on a row that cannot be trusted.
  factory SongRecitation.fromMap(Map<dynamic, dynamic> map) {
    final due = map['due_on'];
    final passed = map['passed_on'];
    if (!isValidDateKey(due)) throw FormatException('Bad due_on', due);
    if (passed != null && !isValidDateKey(passed)) {
      throw FormatException('Bad passed_on', passed);
    }
    return SongRecitation(
      songId: _int(map, 'song_id', min: 1),
      box: _int(map, 'box', min: firstBox, max: lastBox),
      dueOn: due as String,
      passedOn: passed as String?,
      lastReviewedAt: map['last_reviewed_at'] == null
          ? null
          : _time(map, 'last_reviewed_at'),
      reviews: map['reviews'] == null ? 0 : _int(map, 'reviews'),
      lapses: map['lapses'] == null ? 0 : _int(map, 'lapses'),
    );
  }

  final int songId;
  final int box;

  /// `YYYY-MM-DD`, local.
  final String dueOn;

  /// The day the whole song was first recited correctly, or null.
  final String? passedOn;
  final DateTime? lastReviewedAt;
  final int reviews;
  final int lapses;

  Map<String, Object?> toMap() => {
    'song_id': songId,
    'box': box,
    'due_on': dueOn,
    'passed_on': passedOn,
    'last_reviewed_at': lastReviewedAt?.toIso8601String(),
    'reviews': reviews,
    'lapses': lapses,
  };
}
