/// Tamil spelling to the sounds the Kuyil voice was trained on.
///
/// A port of the Tamil rules in Kuyil's `frontend.py`
/// (github.com/zhagaramlabs/kuyil, Apache 2.0). It must give exactly the same
/// sounds as the original; `test/speech/tamil_phones_test.dart` checks it
/// against lines run through the original. English words and numbers are left
/// out: the lyrics have none.
library;

/// Every symbol the model knows; a symbol's place in the list is its id.
const List<String> kuyilSymbols = [
  '<pad>', '<bos>', '<eos>', '<space>', '.', ',', '?', '!', ';', ':', //
  'a', 'a:', 'i', 'i:', 'u', 'u:', 'e', 'e:', 'o', 'o:', 'ai', 'au', 'ux',
  'k', 'g', 'x', 'ng', 'c', 'j', 's', 'ny', 'T', 'D', 'N', 't', 'd', 'dh',
  'n', 'p', 'b', 'm', 'y', 'r', 'l', 'v', 'zh', 'L', 'R', 'tr', 'dr', 'sh',
  'h', 'f', 'z',
  'k:', 'ng:', 'c:', 'ny:', 'T:', 'N:', 't:', 'n:', 'p:', 'm:', 'y:', 'r:',
  'l:', 'v:', 'zh:', 'L:', 'j:', 'sh:', 's:', 'h:',
];

const Set<String> kuyilVowels = {
  'a', 'a:', 'i', 'i:', 'u', 'u:', 'e', 'e:', 'o', 'o:', 'ai', 'au', 'ux', //
};

const Map<String, String> _independent = {
  'அ': 'a', 'ஆ': 'a:', 'இ': 'i', 'ஈ': 'i:', 'உ': 'u', 'ஊ': 'u:', //
  'எ': 'e', 'ஏ': 'e:', 'ஐ': 'ai', 'ஒ': 'o', 'ஓ': 'o:', 'ஔ': 'au',
};

const Map<String, String> _signs = {
  '\u0BBE': 'a:', '\u0BBF': 'i', '\u0BC0': 'i:', '\u0BC1': 'u', //
  '\u0BC2': 'u:', '\u0BC6': 'e', '\u0BC7': 'e:', '\u0BC8': 'ai',
  '\u0BCA': 'o', '\u0BCB': 'o:', '\u0BCC': 'au',
};

const Map<String, String> _letters = {
  'க': 'k', 'ங': 'ng', 'ச': 'c', 'ஞ': 'ny', 'ட': 'T', 'ண': 'N', //
  'த': 't', 'ந': 'n', 'ப': 'p', 'ம': 'm', 'ய': 'y', 'ர': 'r',
  'ல': 'l', 'வ': 'v', 'ழ': 'zh', 'ள': 'L', 'ற': 'R', 'ன': 'n',
  'ஜ': 'j', 'ஷ': 'sh', 'ஶ': 'sh', 'ஸ': 's', 'ஹ': 'h',
};

const String _pulli = '\u0BCD';
const String _aytham = 'ஃ';

/// Each stop's sound after a nasal, and between vowels.
const Map<String, (String, String)> _stops = {
  'k': ('g', 'x'),
  'c': ('j', 's'),
  'T': ('D', 'D'),
  't': ('d', 'dh'),
  'p': ('b', 'b'),
};
const Set<String> _nasals = {'ng', 'ny', 'N', 'n', 'm'};
const Set<String> _sonorants = {..._nasals, 'y', 'r', 'l', 'v', 'zh', 'L'};

/// Two-part vowel signs typed as two characters, joined into one (the part
/// of Unicode NFC that matters for Tamil).
String _compose(String word) => word
    .replaceAll('\u0BC6\u0BBE', '\u0BCA')
    .replaceAll('\u0BC7\u0BBE', '\u0BCB')
    .replaceAll('\u0BC6\u0BD7', '\u0BCC')
    .replaceAll('\u0B92\u0BD7', '\u0B94')
    .replaceAll(RegExp('[\u200B-\u200D\uFEFF]'), '');

/// The sounds of one Tamil word; empty if it has no Tamil letters.
List<String> tamilPhones(String word) {
  final w = _compose(word);
  final segments = <(String phone, bool vowel)>[];
  for (var i = 0; i < w.length; i++) {
    final letter = _letters[w[i]];
    if (letter != null) {
      segments.add((letter, false));
      final next = i + 1 < w.length ? w[i + 1] : '';
      final sign = _signs[next];
      if (sign != null) {
        segments.add((sign, true));
        i++;
      } else if (next == _pulli) {
        i++;
      } else {
        segments.add(('a', true));
      }
    } else if (_independent[w[i]] case final vowel?) {
      segments.add((vowel, true));
    } else if (w[i] == _aytham) {
      segments.add((_aytham, false));
    }
  }

  final vowelCount = segments.where((s) => s.$2).length;
  final out = <String>[];
  for (var j = 0; j < segments.length; j++) {
    final (phone, isVowel) = segments[j];
    final previous = out.isEmpty ? null : out.last;
    final next = j + 1 < segments.length ? segments[j + 1] : null;
    if (isVowel) {
      // A short u at the end of a word is said lightly.
      out.add(phone == 'u' && next == null && vowelCount > 1 ? 'ux' : phone);
    } else if (phone == _aytham) {
      final loan = const {'p': 'f', 'j': 'z'}[next?.$1];
      if (loan != null) j++;
      out.add(loan ?? 'h');
    } else if (next == (phone, false)) {
      out.add(phone == 'R' ? 'tr' : '$phone:');
      j++;
    } else if (phone == 'R' && previous == 'n') {
      out.add('dr');
    } else if (_stops[phone] case (final voiced, final between)) {
      if (previous == null) {
        out.add(phone);
      } else if (_nasals.contains(previous)) {
        final loan =
            (phone == 'c' && previous != 'ny') ||
            (phone == 'T' && previous != 'N');
        out.add(!loan ? voiced : (phone == 'c' ? 's' : phone));
      } else if (_sonorants.contains(previous)) {
        out.add(phone == 'c' ? 's' : voiced);
      } else if (kuyilVowels.contains(previous) && (next?.$2 ?? false)) {
        out.add(between);
      } else {
        out.add(phone);
      }
    } else {
      out.add(phone);
    }
  }
  return out;
}
