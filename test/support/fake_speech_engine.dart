import 'dart:async';
import 'dart:typed_data';

import 'package:thiruppugazh/speech/speech_engine.dart';

/// Records what was asked; each clip plays until [finish] is called.
class FakeSpeechEngine implements SpeechEngine {
  final List<String> made = [];
  final List<String> played = [];
  final Map<SpeechClip, String> _names = {};
  Completer<bool>? _playing;
  void Function(int ms)? onPosition;
  bool fail = false;
  bool released = false;

  @override
  Future<SpeechClip> synthesize(line, voice, pace) async {
    if (fail) throw StateError('no voice');
    final name = '${line.words.join(' ')}/${voice.code}/${pace.code}';
    made.add(name);
    final clip = SpeechClip(
      Uint8List(0),
      line.wordStarts(List.filled(line.phones.length, 10)),
    );
    _names[clip] = name;
    return clip;
  }

  @override
  Future<bool> play(clip, onPosition) {
    played.add(_names[clip]!);
    this.onPosition = onPosition;
    return (_playing = Completer<bool>()).future;
  }

  void finish({bool heard = true}) {
    final playing = _playing;
    _playing = null;
    playing?.complete(heard);
  }

  @override
  Future<void> stop() async => finish(heard: false);

  int dropped = 0;

  @override
  Future<void> dropPending() async => dropped++;

  @override
  Future<void> release() async => released = true;
}
