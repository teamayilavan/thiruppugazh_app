import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruppugazh/speech/listen_controller.dart';
import 'package:thiruppugazh/speech/spoken_line.dart';

import '../support/fake_speech_engine.dart';

void main() {
  late FakeSpeechEngine engine;
  late ListenController controller;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    engine = FakeSpeechEngine();
    controller = ListenController(
      lines: ['வண் சிவ', '', 'ஞான', 'வடி'],
      tuneLength: 2,
      engine: engine,
    );
  });

  testWidgets('reads line after line, skipping empty ones, then stops', (
    tester,
  ) async {
    unawaited(controller.playFrom(0));
    await tester.pump();
    expect(engine.played, ['வண் சிவ/female/steady']);
    // The next line is made while this one is heard.
    expect(engine.made.last, startsWith('ஞான'));

    engine.finish();
    await tester.pump(const Duration(seconds: 2));
    expect(controller.index, 2);
    engine.finish();
    await tester.pump(const Duration(seconds: 2));
    expect(controller.index, 3);
    engine.finish();
    await tester.pump(const Duration(seconds: 2));
    expect(controller.playing, isFalse);
    expect(controller.index, 0);
    expect(engine.made.length, 3, reason: 'each line is made once');
    controller.dispose();
    expect(engine.released, isTrue);
  });

  testWidgets('marks the word being read', (tester) async {
    unawaited(controller.playFrom(0));
    await tester.pump();
    engine.onPosition!(0);
    expect(controller.word, isNull);
    engine.onPosition!(100);
    expect(controller.word, 0);
    final second = controller.lines[0].phones.indexOf('<space>') + 1;
    engine.onPosition!(second * 100);
    expect(controller.word, 1);
    await controller.pause();
    expect(controller.word, isNull);
    // A late report from the stopped clip changes nothing.
    engine.onPosition!(100);
    expect(controller.word, isNull);
    controller.dispose();
  });

  testWidgets('a new voice or pace starts the line again and is remembered', (
    tester,
  ) async {
    unawaited(controller.playFrom(2));
    await tester.pump();
    await controller.setVoice(SpeechVoice.male);
    await tester.pump();
    await controller.setPace(SpeechPace.slow);
    await tester.pump();
    expect(engine.played.last, 'ஞான/male/slow');
    expect(controller.index, 2);
    expect(controller.playing, isTrue);
    await controller.pause();
    controller.dispose();

    final again = ListenController(lines: [], tuneLength: 2, engine: engine);
    await again.loadPrefs();
    expect(again.voice, SpeechVoice.male);
    expect(again.pace, SpeechPace.slow);
    again.dispose();
  });

  testWidgets('a phone call pauses; play says the same line again', (
    tester,
  ) async {
    unawaited(controller.playFrom(2));
    await tester.pump();
    engine.finish(heard: false);
    await tester.pump();
    expect(controller.playing, isFalse);
    expect(controller.index, 2);
    controller.toggle();
    await tester.pump();
    expect(engine.played.length, 2);
    await controller.pause();
    controller.dispose();
  });

  testWidgets('a voice that cannot start says so, and can be tried again', (
    tester,
  ) async {
    engine.fail = true;
    await controller.playFrom(0);
    expect(controller.failed, isTrue);
    expect(controller.playing, isFalse);
    engine.fail = false;
    unawaited(controller.playFrom(0));
    await tester.pump();
    expect(controller.failed, isFalse);
    expect(engine.played.length, 1);
    await controller.pause();
    controller.dispose();
  });

  testWidgets('jumping to another line drops the speech being made', (
    tester,
  ) async {
    unawaited(controller.playFrom(0));
    await tester.pump();
    final before = engine.dropped;
    // The next line is made ahead, so it is kept.
    unawaited(controller.playFrom(2));
    await tester.pump();
    expect(engine.dropped, before);
    unawaited(controller.playFrom(0));
    await tester.pump();
    expect(engine.dropped, before + 1);
    expect(engine.played.last, startsWith('வண் சிவ'));
    await controller.pause();
    controller.dispose();
  });
}
