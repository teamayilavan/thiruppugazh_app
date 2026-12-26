import 'dart:math';
import 'dart:typed_data';

import 'tamil_phones.dart';

/// How fast the voice reads. [fast] is the voice's own speed. Slower than that,
/// vowels are stretched more than consonants, as a person speaking slowly does,
/// and words are kept further apart. [beatStretch] is what that comes to for a
/// whole beat (see [SpokenLine.stretch]).
enum SpeechPace {
  fast('fast', 1.0, 1.0, 1.0, 6, 30, 400),
  steady('steady', 1.3, 1.15, 1.23, 12, 40, 600),
  slow('slow', 1.6, 1.25, 1.44, 20, 50, 900);

  const SpeechPace(
    this.code,
    this.vowelStretch,
    this.consonantStretch,
    this.beatStretch,
    this.wordGapFrames,
    this.breakFrames,
    this.lineGapMs,
  );

  /// Saved in the preferences; do not change.
  final String code;
  final double vowelStretch;
  final double consonantStretch;
  final double beatStretch;

  /// Silence between words, and the shortest at a mark such as "–", in 10 ms
  /// frames.
  final int wordGapFrames;
  final int breakFrames;

  /// Silence after a line; a verse ends with twice this.
  final int lineGapMs;
}

/// The voice's id in the model, and how many 10 ms frames it gives a beat (a
/// short vowel) at its own speed, on average.
enum SpeechVoice {
  female('female', 0, 12.7),
  male('male', 1, 11.1);

  const SpeechVoice(this.code, this.id, this.beatFrames);

  /// Saved in the preferences; do not change.
  final String code;
  final int id;
  final double beatFrames;
}

/// One lyric line made ready for the voice: its sounds, and which of them
/// belong to each word on screen, so the word being said can be marked.
class SpokenLine {
  SpokenLine._(this.phones, this.words, this._wordPhones);

  /// From `<bos>` to `<eos>`.
  final List<String> phones;

  /// The line as shown, cut at spaces. Joined with a space it is the line.
  /// In English letters if it was given them.
  final List<String> words;

  /// For each of [words], its first sound and the one after its last. Both
  /// are the same for a mark that is not spoken, such as "–".
  final List<(int, int)> _wordPhones;

  /// More than `<bos>` and `<eos>`.
  bool get isSpoken => phones.length > 2;

  static final RegExp _pause = RegExp('[–—….,;:]+');
  static final RegExp _separators = RegExp(r'[^\u0B80-\u0BFF,?!]+');
  static final RegExp _parts = RegExp(r'[,?!]|[^,?!\s]+');

  /// Letters in brackets, as in சந்த(ம்), were dropped to fit the tune; the
  /// word is read whole. [english] is the same line in English letters, to
  /// show in place of the Tamil that is spoken.
  factory SpokenLine.parse(String line, {String? english}) {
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
    if (english == null) return SpokenLine._(phones, words, ranges);
    final shown = english.trim().split(RegExp(r'\s+'));
    return SpokenLine._(phones, shown, _match(shown, phones));
  }

  static final RegExp _englishVowel = RegExp(
    'ai|au|ee|oo|[aeiou]',
    caseSensitive: false,
  );

  /// Where each English word is said. The words may be cut in other places
  /// than the spoken ones, but the vowels come in the same order.
  static List<(int, int)> _match(List<String> words, List<String> phones) {
    final vowels = [
      for (var i = 0; i < phones.length; i++)
        if (kuyilVowels.contains(phones[i])) i,
    ];
    final counts = [for (final w in words) _englishVowel.allMatches(w).length];
    final total = counts.fold(0, (sum, n) => sum + n);
    final starts = <int?>[];
    var before = 0;
    for (var w = 0; w < words.length; w++) {
      if (counts[w] == 0 || vowels.isEmpty) {
        starts.add(null);
        continue;
      }
      // A line whose vowels do not add up is matched by how far along it is.
      final vowel = total == vowels.length
          ? before
          : before * vowels.length ~/ total;
      var start = vowels[vowel];
      final opensWithVowel = _englishVowel.matchAsPrefix(words[w]) != null;
      if (!opensWithVowel && _ids[phones[start - 1]]! >= _firstSound) start--;
      starts.add(start);
      before += counts[w];
    }
    final ranges = List.filled(words.length, (0, 0));
    var end = phones.length - 1;
    for (var w = words.length - 1; w >= 0; w--) {
      final start = starts[w];
      ranges[w] = start == null ? (end, end) : (start, end);
      if (start != null) end = start;
    }
    return ranges;
  }

  Int64List get tokens =>
      Int64List.fromList([for (final p in phones) _ids[p]!]);

  /// How much longer than [natural] (the voice's own frames for each sound)
  /// each sound should last. The voice hurries some words and drags others, so
  /// each is brought most of the way to the same time for a beat. The gaps
  /// between words come from [floor] alone, so they are all the same.
  Float32List stretch(SpeechPace pace, SpeechVoice voice, List<int> natural) {
    final out = Float32List.fromList([
      for (final p in phones)
        if (kuyilVowels.contains(p))
          pace.vowelStretch
        else if (_ids[p]! >= _firstSound)
          pace.consonantStretch
        else if (p == '<bos>' || p == '<eos>')
          1
        else
          0,
    ]);
    var start = 1;
    for (var i = 1; i < phones.length; i++) {
      if (_ids[phones[i]]! >= _firstSound) continue;
      var frames = 0.0;
      for (var k = start; k < i; k++) {
        frames += natural[k] * out[k];
      }
      if (frames > 0) {
        final steady =
            _beats(start, i) * voice.beatFrames * pace.beatStretch / frames;
        final by = pow(steady, 0.7).clamp(0.7, 1.4);
        for (var k = start; k < i; k++) {
          out[k] *= by;
        }
      }
      start = i + 1;
    }
    return out;
  }

  /// How long the sounds from [start] to before [end], one word, should take
  /// by the measure of Tamil verse: a short vowel one beat, a long one two, a
  /// doubled consonant one, and a consonant with no vowel after it a half.
  double _beats(int start, int end) {
    var beats = 0.0;
    for (var i = start; i < end; i++) {
      final p = phones[i];
      if (kuyilVowels.contains(p)) {
        beats += p.endsWith(':') || p == 'ai' || p == 'au' ? 2 : 1;
      } else if (p.endsWith(':') || p == 'tr') {
        beats += 1;
      } else if (i + 1 == end || !kuyilVowels.contains(phones[i + 1])) {
        beats += 0.5;
      }
    }
    return beats;
  }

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
