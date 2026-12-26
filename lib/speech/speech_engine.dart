import 'dart:typed_data';

import 'package:flutter/services.dart';

import 'spoken_line.dart';
import 'steady_sound.dart';

/// The audio of one line, and when each of its words starts.
class SpeechClip {
  const SpeechClip(this.pcm, this.wordStartsMs);

  /// 16 kHz, 16-bit, one channel.
  final Uint8List pcm;
  final List<int?> wordStartsMs;
}

/// Makes and plays speech. Behind an interface so tests need no phone.
abstract class SpeechEngine {
  Future<SpeechClip> synthesize(
    SpokenLine line,
    SpeechVoice voice,
    SpeechPace pace,
  );

  /// Completes with true when the clip was heard to its end, false when it
  /// was stopped (by [stop], a phone call or another player).
  Future<bool> play(SpeechClip clip, void Function(int ms) onPosition);

  Future<void> stop();

  /// Gives up speech still being made or waiting; its futures end in an
  /// error. So the line tapped last does not wait for those tapped before.
  Future<void> dropPending();

  /// Stops, and frees the voice model's memory. It loads again when needed.
  Future<void> release();
}

/// The Kuyil voice, run on the phone by `KuyilVoice.kt`. Nothing is sent
/// anywhere.
class KuyilEngine implements SpeechEngine {
  static const MethodChannel _channel = MethodChannel(
    'org.ayilavan.thiruppugazh/voice',
  );

  /// Goes up with each [dropPending] and [release].
  int _round = 0;

  @override
  Future<SpeechClip> synthesize(
    SpokenLine line,
    SpeechVoice voice,
    SpeechPace pace,
  ) async {
    final round = _round;
    final natural = await _channel.invokeMethod<Int64List>('durations', {
      'tokens': line.tokens,
      'voice': voice.id,
    });
    if (round != _round) throw StateError('No longer wanted');
    final result = await _channel
        .invokeMapMethod<String, Object?>('synthesize', {
          'tokens': line.tokens,
          'stretch': line.stretch(pace, voice, natural!),
          'floor': line.floor(pace),
          'voice': voice.id,
        });
    return SpeechClip(
      steadyLoudness(result!['pcm']! as Uint8List),
      line.wordStarts(result['durations']! as Int64List),
    );
  }

  @override
  Future<bool> play(SpeechClip clip, void Function(int ms) onPosition) async {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'position') onPosition(call.arguments as int);
    });
    return await _channel.invokeMethod<bool>('play', clip.pcm) ?? false;
  }

  @override
  Future<void> stop() => _channel.invokeMethod<void>('stop');

  @override
  Future<void> dropPending() {
    _round++;
    return _channel.invokeMethod<void>('dropPending');
  }

  @override
  Future<void> release() {
    // A line still being prepared must not load the model again.
    _round++;
    return _channel.invokeMethod<void>('release');
  }
}
