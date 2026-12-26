import 'dart:convert';

/// A stable fingerprint of a verse's Tamil text, kept with the learner's
/// progress so that a later correction to the lyrics is noticed.
///
/// Only Tamil letters count: spacing, gap marks, punctuation and line breaks
/// do not. The `f1:` prefix names the method. Never change what an existing
/// prefix means, or every learner's verses would look corrected.
String verseFingerprint(List<String> lines) {
  final letters = lines.join().runes.where((r) => r >= 0x0B80 && r <= 0x0BFF);
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode(String.fromCharCodes(letters))) {
    hash ^= byte;
    // Multiply by the FNV prime 0x01000193 in two parts, so the result is
    // the same where integers are doubles (web).
    hash = (hash * 0x193 + ((hash & 0xff) << 24)) & 0xffffffff;
  }
  return 'f1:${hash.toRadixString(16).padLeft(8, '0')}';
}
