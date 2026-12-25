// The app's own reading rules: dart run "marketing v2/studio/speak.dart" <pace> <line>... -> JSON
import 'dart:convert';
import 'dart:io';

import 'package:thiruppugazh/speech/spoken_line.dart';

void main(List<String> args) {
  final pace = SpeechPace.values.byName(args.first);
  stdout.writeln(
    jsonEncode([
      for (final line in args.skip(1).map(SpokenLine.parse))
        {
          'words': line.words,
          'tokens': line.tokens.toList(),
          'stretch': line.stretch(pace).toList(),
          'floor': line.floor(pace).toList(),
          // Which sound each word starts at, by asking with one frame a sound.
          'starts': line.wordStarts(List.filled(line.phones.length, 1)),
        },
    ]),
  );
}
