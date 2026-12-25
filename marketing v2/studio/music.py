"""The soundtracks: python -I music.py <reel> <out.wav>. Everything here is generated, so there is nothing to license.

120 beats a minute, so one beat is exactly 15 frames. The tune uses the five notes of Mohanam (D E F# A B),
played on a plucked string over village drums. Times match the scenes in video.html. The Listen reel also
carries the app's own voice (audio/muthai-f.wav, made by voice.py).
"""
import json
import sys
import wave
from functools import lru_cache
from pathlib import Path

import numpy as np
from scipy.signal import butter, lfilter, resample_poly, sosfilt

SR, STEP = 48000, 0.125                                  # STEP: a sixteenth note
rng = np.random.default_rng(11)

# reel: length, sections (start, end, energy 0-3), risers into a drop, whooshes at cuts, pops, hits, ticks, chimes, voice
REELS = json.loads((Path(__file__).resolve().parent / "reels.json").read_text("utf-8"))

CHORDS = [(38, 50, 57, 62, 66), (43, 55, 59, 62, 66), (47, 59, 62, 66, 69), (45, 57, 61, 64, 69)]   # D G Bm A
TUNES = [
    [74, 0, 78, 0, 81, 81, 0, 78, 83, 0, 81, 0, 78, 0, 76, 0, 74, 0, 76, 78, 0, 76, 0, 74, 71, 0, 74, 0, 76, 0, 0, 0],
    [81, 0, 81, 83, 0, 81, 78, 0, 81, 0, 78, 76, 0, 74, 0, 76, 78, 0, 78, 81, 0, 78, 76, 0, 74, 0, 71, 0, 74, 74, 0, 0],
]


def hz(m):
    return 440 * 2 ** ((m - 69) / 12)


def sec(d):
    return np.arange(int(d * SR)) / SR


def filt(x, kind, f, order=2):
    return sosfilt(butter(order, f, kind, fs=SR, output="sos"), x)


def noise(d, lo, hi, decay=0.0):
    return filt(rng.normal(0, 1, int(d * SR)), "bandpass", [lo, hi]) * np.exp(-sec(d) * decay)


@lru_cache(None)
def pluck(m, d=0.9, bright=0.62):
    """A plucked string (Karplus-Strong), with a little slide into the note as on a veena."""
    n = SR / hz(m)
    size = int(n)
    burst = np.zeros(int(d * SR))
    burst[:size] = filt(rng.uniform(-1, 1, size), "low", 7500, 1)
    a = np.zeros(size + 2)
    a[0], a[size], a[size + 1] = 1, -0.996 * bright, -0.996 * (1 - bright)
    x = lfilter([1], a, burst)
    x = filt(x, "high", 120) + 0.25 * np.sin(2 * np.pi * hz(m) * sec(d)) * np.exp(-sec(d) * 6)
    x *= np.minimum(1, (d - sec(d)) * 20)
    return x / np.abs(x).max()


@lru_cache(None)
def stab(c, d, cutoff):
    sides = []
    for _ in range(2):
        t = np.arange(int(d * SR) * 4) / (SR * 4)
        x = sum(2 * ((hz(m) * 2 ** (k / 1200) * t + rng.random()) % 1) - 1 for m in CHORDS[c][1:] for k in (-10, 9))
        x = filt(filt(resample_poly(x, 1, 4), "low", cutoff), "high", 200)
        t = sec(d)
        sides.append(x * np.exp(-t * 6) * np.minimum(1, t * 400) * np.minimum(1, (d - t) * 60))
    x = np.stack(sides)
    return x / np.abs(x).max()


@lru_cache(None)
def bass(m):
    t = sec(0.22)
    saw = 2 * ((hz(m) * t) % 1) - 1
    return np.tanh(1.7 * (np.sin(2 * np.pi * hz(m) * t) + 0.4 * filt(saw, "low", 800))) * np.minimum(1, t * 400) * np.minimum(1, (0.22 - t) * 50)


def drum(f0, f1, d, slap):
    t = sec(d)
    tone = np.sin(2 * np.pi * np.cumsum(f1 + (f0 - f1) * np.exp(-t * 38)) / SR) * np.exp(-t * 5 / d)
    return (tone * (1 - slap) + noise(d, 900, 5200, 48) * slap) * np.minimum(1, t * 900)


def bell(m, d=1.2):
    t = sec(d)
    return sum(a * np.sin(2 * np.pi * hz(m) * r * t) * np.exp(-t * k) for r, a, k in ((1, 1, 4), (2.76, 0.5, 7), (5.4, 0.25, 12))) * np.minimum(1, t * 800)


def main(reel, path):
    r = REELS[reel]
    total = r["length"]
    size = int((total + 2) * SR)
    drums, music, wet = np.zeros((2, size)), np.zeros((2, size)), np.zeros((2, size))
    duck = np.ones(size)

    def put(bus, at, x, gain, pan=0.0, room=0.0):
        i = int(round(max(at, 0) * SR))
        x = np.atleast_2d(x)[:, : size - i] * gain * np.array([[1 - max(pan, 0)], [1 + min(pan, 0)]])
        bus[:, i:i + x.shape[1]] += x
        wet[:, i:i + x.shape[1]] += x * room

    t = sec(0.3)
    kick = np.tanh(2 * np.sin(2 * np.pi * np.cumsum(47 + 140 * np.exp(-t * 45)) / SR) * np.exp(-t * 11)) + 0.25 * np.exp(-t * 900)
    clap = np.zeros(int(0.25 * SR))
    for at, g in ((0, 0.6), (0.011, 0.7), (0.023, 1)):
        i = int(at * SR)
        clap[i:] += g * noise(0.25, 900, 7000, 24)[: len(clap) - i]
    dhin, na, ta = drum(220, 98, 0.32, 0.12), drum(420, 300, 0.14, 0.45), drum(700, 560, 0.07, 0.65)
    hat, jingle = noise(0.05, 7500, 16000, 90), noise(0.2, 5500, 14000, 20)
    dip = 1 - 0.65 * np.exp(-sec(0.3) * 11)

    for n, (start, end, energy) in enumerate(r["sections"]):
        tune = TUNES[n % 2]
        for k in range(int(round((end - start) / STEP))):
            at, s = start + k * STEP, k % 16
            c = CHORDS[k // 16 % 4]
            note = tune[k % 32]
            fill = end - at <= 0.5 and energy >= 1 and k > 8
            if note and energy:
                put(music, at, pluck(note), [0, 0.3, 0.42, 0.46][energy], 0.1, 0.3)
                if energy == 3:
                    put(music, at, pluck(note + 12), 0.16, -0.35, 0.4)
            elif energy == 0 and k % 4 == 0:            # quiet: a drone and one drum
                put(music, at, pluck([62, 69, 74, 69][k // 4 % 4]), 0.55, 0.1, 0.5)
            if s in ((0, 6, 12) if energy < 3 else (0, 3, 6, 10, 12)) and energy >= 1:
                put(music, at, stab(k // 16 % 4, 0.34, [0, 1700, 4200, 7000][energy]), [0, 0.14, 0.24, 0.28][energy], room=0.25)
            # Village drums: a rolling 3-3-2 with quick answers.
            if s in (0, 3, 6, 8, 11, 14):
                put(drums, at, dhin, [0.44, 0.3, 0.38, 0.42][energy], -0.15, 0.12)
            if energy and s in (2, 5, 7, 10, 13, 15):
                put(drums, at, na, [0, 0.16, 0.26, 0.3][energy], 0.3, 0.12)
            if energy >= 2 and s in (1, 4, 9, 12):
                put(drums, at, ta, 0.16, -0.35, 0.1)
            if fill:
                put(drums, at, na, 0.3 + 0.2 * (0.5 - (end - at)), 0.2, 0.2)
                put(drums, at + STEP / 2, ta, 0.26, -0.2, 0.2)
                continue
            if energy:
                if s in (0, 6, 7, 12) or (energy == 3 and s in (3, 10)):
                    root = c[0]
                    put(music, at, bass(root + (12 if s == 7 else 0)), 0.32)
                if k % 4 == 0:
                    put(drums, at, kick, [0, 0.5, 0.62, 0.66][energy])
                    i = int(round(at * SR))
                    duck[i:i + len(dip)] = np.minimum(duck[i:i + len(dip)], dip)
                if k % 8 == 4:
                    put(drums, at, clap, 0.26, room=0.25)
                put(drums, at, hat, 0.08 if k % 2 == 0 else 0.05, 0.25 if k % 2 else -0.2)
                if k % 4 == 2:
                    put(drums, at, jingle, 0.09)

    for a, b in r.get("risers", []):
        u = sec(b - a) / (b - a)
        put(drums, a, noise(b - a, 1500, 9000) * u ** 2, 0.11, room=0.3)
        for k in range(int((b - a) / STEP)):             # a drum roll that climbs into the drop
            put(drums, a + k * STEP, na, 0.1 + 0.25 * k * STEP / (b - a), 0.2, 0.15)
    for x in r.get("whoosh", []):
        put(drums, x - 0.22, noise(0.3, 900, 8000) * np.sin(np.pi * np.minimum(1, sec(0.3) / 0.3)) ** 2, 0.16, room=0.3)
    t = sec(0.09)
    pop = np.sin(2 * np.pi * np.cumsum(420 + 1300 * (t / 0.09) ** 1.6) / SR) * np.sin(np.pi * t / 0.09) ** 0.6
    for i, x in enumerate(r.get("pops", [])):
        put(drums, x, pop, 0.24, 0.3 * (-1) ** i, 0.15)
    for x in r.get("ticks", []):
        put(drums, x, drum(1500, 1250, 0.06, 0.25), 0.34, room=0.2)
    for x in r.get("chimes", []):                        # the "right answer" run
        for j, m in enumerate((74, 78, 81, 86)):
            put(music, x + j * 0.06, bell(m), 0.16, 0.2 * (j - 1.5), 0.4)
    for x in r.get("hits", []):
        put(drums, x, noise(1.2, 3500, 14000, 4.5), 0.14, room=0.4)
        t = sec(0.6)
        put(drums, x, np.sin(2 * np.pi * np.cumsum(41 + 65 * np.exp(-t * 12)) / SR) * np.exp(-t * 6), 0.42)
    end = r["sections"][-1][1]                           # everything lands together and rings
    put(music, end, stab(0, 0.9, 6000), 0.36, room=0.6)
    for m in (62, 69, 74, 78):
        put(music, end, pluck(m, 1.6), 0.3, room=0.5)
    put(drums, end, kick, 0.6), put(drums, end, dhin, 0.5, room=0.4), put(music, end, bell(86, 1.6), 0.14, room=0.6)

    n = 2 ** int(np.ceil(np.log2(size + SR)))
    ir = rng.normal(0, 1, (2, SR)) * np.exp(-sec(1) * 6.5)
    space = np.fft.irfft(np.fft.rfft(wet, n) * np.fft.rfft(ir, n), n)[:, :size]
    out = drums + music * duck + filt(space, "high", 300) * 0.018 * duck
    out = np.tanh(out * 1.1)
    out *= 0.8 / np.abs(out).max()
    if "voice" in r:
        name, at, upto = r["voice"]
        with wave.open(str(Path(__file__).resolve().parent / "audio" / f"{name}.wav")) as w:
            v = np.frombuffer(w.readframes(w.getnframes()), "<i2") / 32768
        v = v[: int(upto * 16000)].copy()
        for m in json.loads((Path(__file__).resolve().parent / "audio" / f"{name}.json").read_text("utf-8")):
            line = v[int(m["at"] * 16000):int(m["end"] * 16000)]    # lines differ by 7 dB as spoken; bring them level
            if len(line):
                line *= 0.12 / np.sqrt(np.mean(line ** 2))
        v = filt(resample_poly(np.tanh(v * 1.1), 3, 1), "high", 90)
        v *= 0.85 / np.abs(v).max()
        i, level = int(at * SR), np.ones(size)
        level[max(0, i - SR // 5):i + len(v)] = 0.4      # the music steps back while the words are read
        level = np.convolve(level, np.ones(SR // 5) / (SR // 5), "same")
        out *= level
        out[:, i:i + len(v)] += v
        out /= max(1, np.abs(out).max() / 0.9)
    out = out[:, : int(total * SR)]
    out[:, -int(0.15 * SR):] *= np.linspace(1, 0, int(0.15 * SR))
    with wave.open(path, "wb") as w:
        w.setparams((2, 2, SR, 0, "NONE", ""))
        w.writeframes((out.T * 32767).astype("<i2").tobytes())


if __name__ == "__main__":
    main(*sys.argv[1:])
