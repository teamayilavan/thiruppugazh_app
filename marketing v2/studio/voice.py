"""The app's real reading voice, on this computer: python voice.py <out> <female|male> <pace> <line>...

Writes <out>.wav (16 kHz) and <out>.json (when each word starts, in seconds). Same models and steps as
KuyilVoice.kt, so what a video plays is what the app says.
"""
import json
import shutil
import subprocess
import sys
import tempfile
import wave
from pathlib import Path

import numpy as np
import onnxruntime as ort

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
STATES = [("memory", 256), ("gru1", 160), ("gru2", 128), ("gru3", 128), ("frame_state", 164)]


def load(name):
    o = ort.SessionOptions()
    o.intra_op_num_threads = 1
    return ort.InferenceSession(str(REPO / "android/app/src/main/assets/kuyil" / name), o)


def dart(*args):
    return subprocess.run([shutil.which("dart"), "run", "marketing v2/studio/speak.dart", *args],
                          cwd=REPO, capture_output=True, check=True).stdout.decode("utf-8")


def say(pace, voice, timings, lines):
    raw = dart("say", pace, voice, json.dumps(timings), *lines)
    return json.loads(raw[raw.index("["):])


def level(clips):
    """The app's steady loudness (lib/speech/steady_sound.dart), on each line."""
    with tempfile.TemporaryDirectory() as d:
        files = [Path(d) / f"{i}.raw" for i in range(len(clips))]
        for f, x in zip(files, clips):
            f.write_bytes((np.clip(x, -1, 1) * 32767).round().astype("<i2").tobytes())
        dart("level", *map(str, files))
        return [np.frombuffer(f.read_bytes(), "<i2") / 32767 for f in files]


def main(out, voice, pace, *lines):
    acoustic, conditioning, step = load("acoustic.onnx"), load("conditioning.onnx"), load("vocoder_step.onnx")
    gap = {"fast": 0.4, "steady": 0.6, "slow": 0.9}[pace]
    clips, marks, at = [], [], 0.0

    def sound(spoken, stretch, floor):
        return acoustic.run(None, {
            "tokens": np.array([spoken["tokens"]], np.int64), "voice": np.array([voice == "male"], np.int64),
            "stretch": np.array([stretch], np.float32), "floor": np.array([floor], np.int64)})[:2]

    # The voice's own timing first, then again with every word at a steady pace.
    timings = [sound(s, [1.0] * len(s["tokens"]), [0] * len(s["tokens"]))[1].reshape(-1).tolist()
               for s in say(pace, voice, [], lines)]
    for spoken in say(pace, voice, timings, lines):
        f, d = sound(spoken, spoken["stretch"], spoken["floor"])
        f, d = f.reshape(-1, 20), d.reshape(-1)
        padded = np.concatenate([f[:1], f, f[-1:]]).astype(np.float32)
        periods = np.clip(np.rint(256 / 2 ** (np.clip(padded[:, 18], -10, 10).astype(float) + 1.5)), 32, 255).astype(np.int64)
        c = conditioning.run(None, {"features": padded[None], "periods": periods[None]})[0].reshape(-1, 80)
        state = [np.zeros((1, n), np.float32) for _, n in STATES]
        samples = []
        for k in range(len(f) * 4):
            res = step.run(None, {"conditioning": c[k:k + 1], "period": periods[k // 4 + 1:k // 4 + 2],
                                  **{n: s for (n, _), s in zip(STATES, state)}})
            samples.append(res[0].reshape(-1))
            state = res[1:]
        x, last = np.concatenate(samples).astype(float), 0.0
        for i, s in enumerate(x):
            x[i] = last = s + 0.85 * last
        begin = np.concatenate([[0], np.cumsum(d) * 0.01])
        marks.append({"at": at, "end": at + len(x) / 16000, "words": spoken["words"],
                      "starts": [None if s is None else round(at + float(begin[s // 10]), 3) for s in spoken["starts"]]})
        clips.append(x)
        at += len(x) / 16000 + gap
    data = np.concatenate([part for x in level(clips) for part in (x, np.zeros(int(gap * 16000)))])
    with wave.open(f"{out}.wav", "wb") as w:
        w.setparams((1, 2, 16000, 0, "NONE", ""))
        w.writeframes((data * 32767).astype("<i2").tobytes())
    Path(f"{out}.json").write_text(json.dumps(marks, ensure_ascii=False), "utf-8")
    print(out, round(at, 2), "s", [(m["words"], m["starts"]) for m in marks])


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main(*sys.argv[1:])
