"""The app's real reading voice, on this computer: python voice.py <out> <female|male> <pace> <line>...

Writes <out>.wav (16 kHz) and <out>.json (when each word starts, in seconds). Same models and steps as
KuyilVoice.kt, so what a video plays is what the app says.
"""
import json
import shutil
import subprocess
import sys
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


def main(out, voice, pace, *lines):
    raw = subprocess.run([shutil.which("dart"), "run", "marketing v2/studio/speak.dart", pace, *lines],
                         cwd=REPO, capture_output=True, check=True).stdout.decode("utf-8")
    acoustic, conditioning, step = load("acoustic.onnx"), load("conditioning.onnx"), load("vocoder_step.onnx")
    gap = {"fast": 0.4, "steady": 0.6, "slow": 0.9}[pace]
    pcm, marks, at = [], [], 0.0
    for spoken in json.loads(raw[raw.index("["):]):
        f, d = acoustic.run(None, {
            "tokens": np.array([spoken["tokens"]], np.int64), "voice": np.array([voice == "male"], np.int64),
            "stretch": np.array([spoken["stretch"]], np.float32), "floor": np.array([spoken["floor"]], np.int64)})[:2]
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
        pcm += [x, np.zeros(int(gap * 16000))]
        at += len(x) / 16000 + gap
    data = np.clip(np.concatenate(pcm), -1, 1)
    with wave.open(f"{out}.wav", "wb") as w:
        w.setparams((1, 2, 16000, 0, "NONE", ""))
        w.writeframes((data * 32767).astype("<i2").tobytes())
    Path(f"{out}.json").write_text(json.dumps(marks, ensure_ascii=False), "utf-8")
    print(out, round(at, 2), "s", [(m["words"], m["starts"]) for m in marks])


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main(*sys.argv[1:])
