import 'dart:math';
import 'dart:typed_data';

/// Every line's loudness, in dB below the loudest a sample can be. The voice
/// itself gives lines up to 15 dB apart.
const double steadyLevelDb = -18;

/// How much of a rise or fall inside a line is taken out (1 is all of it).
const double _withinLine = 0.7;

/// 10 ms at 16 kHz.
const int _frame = 160;

/// Frames on each side that are heard together: a quarter of a second.
const int _around = 25;

/// [pcm] (16-bit, 16 kHz, one channel) at a steady loudness, so no line or
/// word stands out as louder or softer than the rest.
Uint8List steadyLoudness(Uint8List pcm) {
  final input = ByteData.sublistView(pcm);
  final samples = pcm.length ~/ 2;
  final frames = samples ~/ _frame;
  if (frames == 0) return pcm;

  final power = Float64List(frames);
  for (var f = 0; f < frames; f++) {
    var sum = 0.0;
    for (var i = f * _frame; i < (f + 1) * _frame; i++) {
      final s = input.getInt16(i * 2, Endian.little) / 32768;
      sum += s * s;
    }
    power[f] = sum / _frame;
  }
  final loudest = power.reduce(max);
  if (loudest <= 0) return pcm;

  // Silence says nothing about how loud the voice is.
  final spoken = [for (final p in power) p > loudest * 1e-3];
  double? levelOf(int from, int to) {
    var sum = 0.0;
    var count = 0;
    for (var f = max(0, from); f < min(frames, to); f++) {
      if (!spoken[f]) continue;
      sum += power[f];
      count++;
    }
    return count == 0 ? null : 10 * log(sum / count) / ln10;
  }

  final whole = levelOf(0, frames)!;
  final gain = [
    for (var f = 0; f < frames; f++)
      steadyLevelDb -
          whole +
          _withinLine *
              (whole - (levelOf(f - _around, f + _around + 1) ?? whole)).clamp(
                -8.0,
                8.0,
              ),
  ];
  // Changes slowly, so the change itself is not heard.
  final smooth = [
    for (var f = 0; f < frames; f++)
      () {
        var sum = 0.0;
        for (var i = f - 10; i <= f + 10; i++) {
          sum += gain[i.clamp(0, frames - 1)];
        }
        return pow(10, (sum / 21).clamp(-15.0, 15.0) / 20).toDouble();
      }(),
  ];

  final output = Uint8List(pcm.length);
  final out = ByteData.sublistView(output);
  for (var i = 0; i < samples; i++) {
    final at = ((i - _frame / 2) / _frame).clamp(0.0, frames - 1.0);
    final f = at.floor();
    final next = min(f + 1, frames - 1);
    final g = smooth[f] + (smooth[next] - smooth[f]) * (at - f);
    final s = _soften(input.getInt16(i * 2, Endian.little) / 32768 * g);
    out.setInt16(i * 2, (s * 32767).round(), Endian.little);
  }
  return output;
}

/// Rounds off a peak instead of cutting it.
double _soften(double s) {
  const knee = 0.7;
  final a = s.abs();
  if (a <= knee) return s;
  final x = 2 * (a - knee) / (1 - knee);
  final tanh = 1 - 2 / (exp(x) + 1);
  return s.sign * (knee + (1 - knee) * tanh);
}
