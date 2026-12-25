import 'dart:typed_data';

import 'tamil_phones.dart';

/// How fast the voice reads. [fast] is the voice's own speed. Slower than that,
/// vowels are stretched more than consonants, as a person speaking slowly does,
/// and words are kept further apart.
enum SpeechPace {
  fast('fast', 1.0, 1.0, 6, 30, 400),
  steady('steady', 1.3, 1.15, 12, 40, 600),
  slow('slow', 1.6, 1.25, 20, 50, 900);

  const SpeechPace(
    this.code,
    this.vowelStretch,
    this.consonantStretch,
    this.wordGapFrames,
    this.breakFrames,
    this.lineGapMs,
  );

  /// Saved in the preferences; do not change.
  final String code;
  final double vowelStretch;
  final double consonantStretch;

  /// Shortest silence between words and at a mark such as "–", in 10 ms frames.
  final int wordGapFrames;
  final int breakFrames;

  /// Silence after a line; a verse ends with twice this.
  final int lineGapMs;
}

/// The voice's id in the model.
enum SpeechVoice {
  female('female', 0),
  male('male', 1);

  const SpeechVoice(this.code, this.id);

  /// Saved in the preferences; do not change.
  final String code;
  final int id;
}

/// One lyric line made ready for the voice: its sounds, and which of them
/// belong to each word on screen, so the word being said can be marked.
class SpokenLine {
  SpokenLine._(this.phones, this.words, this._wordPhones);

  /// From `<bos>` to `<eos>`.
  final List<String> phones;

  /// The line as shown, cut at spaces. Joined with a space it is the line.
  final List<String> words;

  /// For each of [words], its first sound and the one after its last. Both
  /// are the same for a mark that is not spoken, such as "–".
  final List<(int, int)> _wordPhones;

  bool get isSpoken => _wordPhones.any((r) => r.$2 > r.$1);

  static final RegExp _pause = RegExp('[–—….,;:]+');
  static final RegExp _separators = RegExp(r'[^\u0B80-\u0BFF,?!]+');
  static final RegExp _parts = RegExp(r'[,?!]|[^,?!\s]+');

  /// Letters in brackets, as in சந்த(ம்), were dropped to fit the tune; the
  /// word is read whole.
  factory SpokenLine.parse(String line) {
    final words = line.trim().split(RegExp(r'\s+'));
    final phones = <String>['<bos>'];
    final ranges = <(int, int)>[];
    // The gap owed before the next word: nothing until one has been said.
    String? gap;
    for (final word in words) {
      int? start;
      var end = phones.length;
      final spoken = word
          .replaceAll(RegExp('[()\u200B-\u200D\uFEFF]'), '')
          .replaceAll(_pause, ',')
          .replaceAll(_separators, ' ');
      for (final match in _parts.allMatches(spoken)) {
        final part = match[0]!;
        if (part.length == 1 && ',?!'.contains(part)) {
          // Several marks together are one pause, and none starts a line.
          if (gap == '<space>') gap = part;
          continue;
        }
        final sounds = tamilPhones(part);
        if (sounds.isEmpty) continue;
        if (gap != null) phones.add(gap);
        start ??= phones.length;
        phones.addAll(sounds);
        end = phones.length;
        gap = '<space>';
      }
      ranges.add((start ?? end, end));
    }
    // A question or a call keeps its tune at the end of the line.
    if (gap == '?' || gap == '!') phones.add(gap!);
    phones.add('<eos>');
    return SpokenLine._(phones, words, ranges);
  }

  Int64List get tokens =>
      Int64List.fromList([for (final p in phones) _ids[p]!]);

  Float32List stretch(SpeechPace pace) => Float32List.fromList([
    for (final p in phones)
      if (kuyilVowels.contains(p))
        pace.vowelStretch
      else if (_ids[p]! >= _firstSound)
        pace.consonantStretch
      else
        1,
  ]);

  /// The fewest frames each sound may take.
  Int64List floor(SpeechPace pace) => Int64List.fromList([
    for (final p in phones)
      switch (p) {
        '<space>' => pace.wordGapFrames,
        ',' || '?' || '!' => pace.breakFrames,
        _ => 0,
      },
  ]);

  /// When each word starts, in ms, given how many frames each sound took.
  /// A mark that is not spoken has null.
  List<int?> wordStarts(List<int> durations) {
    final starts = <int>[0];
    for (final d in durations) {
      starts.add(starts.last + d * 10);
    }
    return [
      for (final (start, end) in _wordPhones)
        end > start ? starts[start] : null,
    ];
  }

  static const int _firstSound = 10;
  static final Map<String, int> _ids = {
    for (var i = 0; i < kuyilSymbols.length; i++) kuyilSymbols[i]: i,
  };
}
