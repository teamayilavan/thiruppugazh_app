"""The soundtracks: python -I music.py <reel> <out.wav>.

A solo veena recording, one passage per reel, with a few soft sounds on top. The recording is L. Ramakrishnan's
improvisation in raga Kiravani, made at home (nobody sings or speaks in the passages used), CC0:
https://commons.wikimedia.org/wiki/File:Kiravani-L_Ramakrishnan.ogg
Passages (reels.json, "music": seconds into the recording) start on a phrase. Stay within 472-595 or 671-707:
voicecheck.py found no voice there. The Listen reel also carries
the app's own voice (audio/muthai-f.wav, made by voice.py).
"""
import json
import subprocess
import sys
import wave
from pathlib import Path

import numpy as np
from scipy.ndimage import uniform_filter1d
from scipy.signal import butter, resample_poly, sosfilt

SR = 48000
HERE = Path(__file__).resolve().parent
rng = np.random.default_rng(11)


def sec(d):
    return np.arange(int(d * SR)) / SR


def filt(x, kind, f, order=2):
    return sosfilt(butter(order, f, kind, fs=SR, output="sos"), x)


def bell(f, d=1.8):
    t = sec(d)
    return sum(a * np.sin(2 * np.pi * f * r * t) * np.exp(-t * k) for r, a, k in ((1, 1, 3), (2.76, 0.35, 6), (5.4, 0.12, 11))) * np.minimum(1, t * 500)


def main(reel, path):
    r = json.loads((HERE / "reels.json").read_text("utf-8"))[reel]
    total = r["length"]
    size = int(total * SR)
    # Highs and rumble trimmed a little, loud and soft notes brought closer so it carries on a phone.
    raw = subprocess.run(["ffmpeg", "-v", "error", "-ss", str(r["music"] - 0.05), "-t", str(total + 1), "-i", str(HERE / "audio/veena-kiravani.ogg"),
                          "-af", "highpass=f=70,afftdn=nr=8:nf=-45,acompressor=threshold=-26dB:ratio=3:attack=4:release=200:makeup=2",
                          "-ac", "2", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True, check=True).stdout
    music = np.frombuffer(raw, "<f4").reshape(-1, 2).T[:, :size].astype(float)
    music *= 0.12 / np.sqrt(np.mean(music ** 2))
    music[:, : SR // 20] *= np.linspace(0, 1, SR // 20)
    fade = int(2.5 * SR)
    music[:, -fade:] *= np.cos(np.linspace(0, np.pi / 2, fade)) ** 1.5

    fx = np.zeros(size + 3 * SR)

    def put(at, x, gain):
        i = int(max(at, 0) * SR)
        fx[i:i + len(x)] += x * gain

    t = sec(0.7)
    for x in r.get("whoosh", []):                        # the feather's eye opening: a breath of air
        put(x - 0.3, filt(rng.normal(0, 1, len(t)), "bandpass", [500, 3500]) * np.sin(np.pi * t / 0.7) ** 2, 0.028)
    t = sec(0.12)
    for x in r.get("ticks", []):                         # a wooden tap
        put(x, np.sin(2 * np.pi * 900 * t) * np.exp(-t * 55) * np.minimum(1, t * 900), 0.12)
    for x in r.get("chimes", []):                        # right answer: two temple bells, in tune with the veena
        put(x, bell(r["sa"] * 4), 0.06)
        put(x + 0.16, bell(r["sa"] * 6), 0.05)

    out = music + fx[:size]
    if "voice" in r:
        name, at, upto = r["voice"]
        with wave.open(str(HERE / "audio" / f"{name}.wav")) as w:
            v = np.frombuffer(w.readframes(w.getnframes()), "<i2") / 32768
        v = v[: int(upto * 16000)].copy()
        for m in json.loads((HERE / "audio" / f"{name}.json").read_text("utf-8")):
            line = v[int(m["at"] * 16000):int(m["end"] * 16000)]    # lines differ by 7 dB as spoken; bring them level
            if len(line):
                line *= 0.12 / np.sqrt(np.mean(line ** 2))
        v = filt(resample_poly(np.tanh(v * 1.1), 3, 1), "high", 90) * 1.35
        i, level = int(at * SR), np.ones(size)
        level[max(0, i - SR // 3):i + len(v) + SR // 5] = 0.22      # the veena steps back while the words are read
        out = out * uniform_filter1d(level, SR // 2, mode="nearest")
        out[:, i:i + len(v)] += v
    out *= 0.9 / np.abs(out).max()
    with wave.open(path, "wb") as w:
        w.setparams((2, 2, SR, 0, "NONE", ""))
        w.writeframes((out.T * 32767).astype("<i2").tobytes())


if __name__ == "__main__":
    main(*sys.argv[1:])
