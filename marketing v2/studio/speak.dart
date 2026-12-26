// The app's own reading rules, for voice.py.
//   dart run "marketing v2/studio/speak.dart" say <pace> <voice> <timings> <line>... -> JSON
//     <timings>: the voice's own frames for each sound of each line, or [] when not known yet
//   dart run "marketing v2/studio/speak.dart" level <file>...
//     brings each file of raw 16-bit sound to the app's steady loudness
import 'dart:convert';
import 'dart:io';

import 'package:thiruppugazh/speech/spoken_line.dart';
import 'package:thiruppugazh/speech/steady_sound.dart';

void main(List<String> args) {
  if (args.first == 'level') {
    for (final path in args.skip(1)) {
      final file = File(path);
      file.writeAsBytesSync(steadyLoudness(file.readAsBytesSync()));
    }
    return;
  }
  final pace = SpeechPace.values.byName(args[1]);
  final voice = SpeechVoice.values.byName(args[2]);
  final timings = jsonDecode(args[3]) as List;
  stdout.writeln(
    jsonEncode([
      for (final (i, line)
          in args.skip(4).map((l) => SpokenLine.parse(l)).indexed)
        {
          'words': line.words,
          'tokens': line.tokens.toList(),
          if (timings.isNotEmpty)
            'stretch': line
                .stretch(pace, voice, (timings[i] as List).cast<int>())
                .toList(),
          'floor': line.floor(pace).toList(),
          // Which sound each word starts at, by asking with one frame a sound.
          'starts': line.wordStarts(List.filled(line.phones.length, 1)),
        },
    ]),
  );
}
