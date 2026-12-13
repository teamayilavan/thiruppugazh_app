import 'package:flutter/widgets.dart';

final _spaces = RegExp(r'\s+');
final _gapMark = RegExp(r'^\.+$');

/// [line] with only the first letter of each word, as a recall hint. A letter
/// is a whole grapheme, so a consonant keeps its vowel sign or pulli.
String firstLettersHint(String line) => line
    .split(_spaces)
    .where((word) => word.isNotEmpty)
    .map((word) => _gapMark.hasMatch(word) ? word : '${word.characters.first}…')
    .join(' ');
