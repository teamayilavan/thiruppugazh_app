import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/data/models/learning_models.dart';

void main() {
  final songRow = {
    'song_id': 7,
    'added_at': '2027-01-04T07:12:00.000',
    'first_verse': 4,
    'last_verse': null,
    'paused': 0,
  };
  final verseRow = {
    'song_id': 7,
    'verse_index': 4,
    'verse_hash': 'f1:9c2e41a7',
    'box': 3,
    'due_on': '2027-01-15',
    'introduced_at': '2027-01-04T07:15:00.000',
    'last_reviewed_at': null,
    'reviews': 0,
    'lapses': 0,
  };

  test('rows round trip', () {
    expect(LearningSong.fromMap(songRow).toMap(), songRow);
    expect(VerseProgress.fromMap(verseRow).toMap(), verseRow);
  });

  test('bad rows are refused', () {
    for (final bad in <Map<String, Object?>>[
      {...songRow, 'first_verse': -1},
      {...songRow, 'last_verse': 3},
      {...songRow, 'paused': 2},
      {...songRow, 'song_id': '7'},
      {...songRow, 'added_at': 'yesterday'},
    ]) {
      expect(() => LearningSong.fromMap(bad), throwsFormatException);
    }
    for (final bad in <Map<String, Object?>>[
      {...verseRow, 'box': 0},
      {...verseRow, 'box': 7},
      {...verseRow, 'verse_index': -1},
      {...verseRow, 'due_on': '2027-13-01'},
      {...verseRow, 'verse_hash': null},
      {...verseRow, 'reviews': -1},
      {...verseRow, 'last_reviewed_at': 5},
    ]) {
      expect(() => VerseProgress.fromMap(bad), throwsFormatException);
    }
  });
}
