import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../utils/app_logger.dart';
import 'speech_engine.dart';
import 'spoken_line.dart';

/// Reads a song's word-separated lines aloud, one after another, and says
/// which line and word is being read. [english] has the same lines in English
/// letters, to show in their place.
class ListenController extends ChangeNotifier {
  ListenController({
    required List<String> lines,
    List<String>? english,
    required this.tuneLength,
    required SpeechEngine engine,
  }) : _engine = engine,
       lines = [
         for (final (i, line) in lines.indexed)
           SpokenLine.parse(line, english: english?[i]),
       ];

  final List<SpokenLine> lines;

  /// Lines in a verse; the voice rests longer after each verse.
  final int tuneLength;
  final SpeechEngine _engine;

  int _index = 0;
  int? _word;
  bool _playing = false;
  bool _failed = false;
  bool _disposed = false;
  SpeechVoice _voice = SpeechVoice.female;
  SpeechPace _pace = SpeechPace.steady;

  /// Goes up whenever what should be heard changes, so a loop still waiting
  /// on older work knows to give up.
  int _run = 0;

  /// The line being read and the next one, made ahead so there is no wait.
  final Map<int, Future<SpeechClip>> _clips = {};

  int get index => _index;

  /// The word being read in the current line, or null between lines.
  int? get word => _word;
  bool get playing => _playing;
  bool get failed => _failed;
  SpeechVoice get voice => _voice;
  SpeechPace get pace => _pace;

  Future<void> loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (_disposed) return;
    final voice = prefs.getString(AppConstants.listenVoicePrefsKey);
    final pace = prefs.getString(AppConstants.listenPacePrefsKey);
    _voice = SpeechVoice.values.firstWhere(
      (v) => v.code == voice,
      orElse: () => _voice,
    );
    _pace = SpeechPace.values.firstWhere(
      (p) => p.code == pace,
      orElse: () => _pace,
    );
    notifyListeners();
  }

  Future<void> setVoice(SpeechVoice voice) async {
    if (voice == _voice) return;
    _voice = voice;
    _soundChanged();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.listenVoicePrefsKey, voice.code);
  }

  Future<void> setPace(SpeechPace pace) async {
    if (pace == _pace) return;
    _pace = pace;
    _soundChanged();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.listenPacePrefsKey, pace.code);
  }

  /// Starts the current line again in the new voice or pace.
  void _soundChanged() {
    _clips.clear();
    if (_playing) {
      unawaited(playFrom(_index));
    } else {
      notifyListeners();
    }
  }

  int? _spokenFrom(int index) {
    for (var i = index; i < lines.length; i++) {
      if (lines[i].isSpoken) return i;
    }
    return null;
  }

  Future<void> playFrom(int index) async {
    final run = ++_run;
    _playing = true;
    _failed = false;
    try {
      int? line = _spokenFrom(index);
      // Shown at once, before the voice is ready.
      if (line != null) _index = line;
      _word = null;
      notifyListeners();
      await _engine.stop();
      if (run != _run) return;
      if (line != null && !_clips.containsKey(line)) {
        // Jumped elsewhere: what was being made is not needed now.
        _clips.clear();
        await _engine.dropPending();
      }
      while (line != null) {
        if (run != _run) return;
        final next = _spokenFrom(line + 1);
        _clips.removeWhere((i, _) => i != line && i != next);
        final clip = await _clip(line);
        if (run != _run) return;
        if (next != null) _clip(next).ignore();
        _index = line;
        notifyListeners();
        final heard = await _engine.play(
          clip,
          (ms) => _onPosition(run, clip, ms),
        );
        if (run != _run) return;
        if (!heard) {
          // A call or another player took over: wait to be asked again.
          return pause();
        }
        _word = null;
        notifyListeners();
        if (next != null) {
          await Future<void>.delayed(
            Duration(
              milliseconds: _pace.lineGapMs * (_endsVerse(line) ? 2 : 1),
            ),
          );
        }
        line = next;
      }
      if (run != _run) return;
      // The end: play starts from the top again.
      _index = 0;
      await pause();
    } catch (e, stackTrace) {
      if (run != _run) return;
      AppLogger.error('Reading aloud failed', error: e, stackTrace: stackTrace);
      _clips.clear();
      _playing = false;
      _failed = true;
      _word = null;
      notifyListeners();
    }
  }

  Future<SpeechClip> _clip(int line) =>
      _clips[line] ??= _engine.synthesize(lines[line], _voice, _pace);

  bool _endsVerse(int line) =>
      (line + 1) % (tuneLength > 0 ? tuneLength : 2) == 0;

  void _onPosition(int run, SpeechClip clip, int ms) {
    if (run != _run) return;
    final starts = clip.wordStartsMs;
    int? word;
    for (var i = 0; i < starts.length; i++) {
      if (starts[i] case final start? when start <= ms) word = i;
    }
    if (word == _word) return;
    _word = word;
    notifyListeners();
  }

  /// Stops; [playFrom] the current [index] says that line again from its start.
  Future<void> pause() async {
    _run++;
    _playing = false;
    _word = null;
    notifyListeners();
    await _engine.stop();
  }

  void toggle() => unawaited(_playing ? pause() : playFrom(_index));

  /// Moves to the line before or after, reading it if already reading.
  void step(int by) {
    var i = _index + by;
    while (i >= 0 && i < lines.length && !lines[i].isSpoken) {
      i += by;
    }
    if (i < 0 || i >= lines.length) return;
    if (_playing) {
      unawaited(playFrom(i));
    } else {
      _index = i;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _run++;
    _engine.release().ignore();
    super.dispose();
  }
}
