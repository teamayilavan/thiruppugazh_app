import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/speech/speech_engine.dart';
import 'package:thiruppugazh/speech/spoken_line.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('org.ayilavan.thiruppugazh/voice');

  /// Leaving the page frees the voice model. A line still being prepared must
  /// not ask for it again, or it would stay in memory.
  for (final leaves in [true, false]) {
    test(
      leaves
          ? 'nothing is spoken after release, so the model stays freed'
          : 'nothing is spoken for a line that was dropped',
      () async {
        final calls = <String>[];
        final timing = Completer<Int64List>();
        binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
          call,
        ) async {
          calls.add(call.method);
          return call.method == 'durations' ? timing.future : null;
        });
        addTearDown(
          () => binding.defaultBinaryMessenger.setMockMethodCallHandler(
            channel,
            null,
          ),
        );

        final engine = KuyilEngine();
        final line = SpokenLine.parse('முருகா');
        final clip = engine.synthesize(
          line,
          SpeechVoice.female,
          SpeechPace.steady,
        );
        final gaveUp = expectLater(clip, throwsStateError);
        await (leaves ? engine.release() : engine.dropPending());
        timing.complete(Int64List(line.tokens.length));
        await gaveUp;
        expect(calls, isNot(contains('synthesize')));
      },
    );
  }
}
