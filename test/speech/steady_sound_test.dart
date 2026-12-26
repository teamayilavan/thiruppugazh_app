import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:thiruppugazh/speech/steady_sound.dart';

/// A tone of [seconds] at each of [levels], one after another.
Uint8List _tone(List<double> levels, {double seconds = 1}) {
  final each = (16000 * seconds).round();
  final data = ByteData(each * levels.length * 2);
  for (var i = 0; i < each * levels.length; i++) {
    final s = levels[i ~/ each] * sin(2 * pi * 200 * i / 16000);
    data.setInt16(i * 2, (s * 32767).round(), Endian.little);
  }
  return data.buffer.asUint8List();
}

double _db(Uint8List pcm, double from, double to) {
  final data = ByteData.sublistView(pcm);
  var sum = 0.0;
  var n = 0;
  for (var i = (from * 16000).round(); i < (to * 16000).round(); i++) {
    final s = data.getInt16(i * 2, Endian.little) / 32768;
    sum += s * s;
    n++;
  }
  return 10 * log(sum / n) / ln10;
}

void main() {
  test('a soft line and a loud line come out alike', () {
    final soft = steadyLoudness(_tone([0.06]));
    final loud = steadyLoudness(_tone([0.6]));
    expect(_db(soft, 0, 1), closeTo(steadyLevelDb, 0.5));
    expect(_db(loud, 0, 1), closeTo(steadyLevelDb, 0.5));
  });

  test('a rise inside a line is mostly taken out', () {
    final before = _tone([0.1, 0.2]);
    final after = steadyLoudness(before);
    double rise(Uint8List pcm) => _db(pcm, 1.5, 1.9) - _db(pcm, 0.1, 0.5);
    expect(rise(before), closeTo(6, 0.1));
    expect(rise(after).abs(), lessThan(2.5));
  });

  test('silence stays silent, and nothing is too short', () {
    expect(steadyLoudness(_tone([0])), everyElement(0));
    expect(steadyLoudness(Uint8List(0)), isEmpty);
    expect(steadyLoudness(Uint8List(10)).length, 10);
    final gap = steadyLoudness(_tone([0.1, 0, 0.1]));
    expect(_db(_tone([0.1, 0, 0.1]), 1.2, 1.8), _db(gap, 1.2, 1.8));
    expect(gap.length, _tone([0.1, 0, 0.1]).length);
  });
}
