"""voicecheck.py out.json file...: how much of each second is a singing or speaking voice, by demucs (vocals stem vs the rest)."""
import json
import subprocess
import sys
import time

import numpy as np
import torch
from demucs.apply import apply_model
from demucs.pretrained import get_model

dev = "cuda" if torch.cuda.is_available() else "cpu"
model = get_model("htdemucs").to(dev).eval()
sr = model.samplerate
out = {}
for f in sys.argv[2:]:
    t0 = time.time()
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", f, "-ac", "2", "-ar", str(sr), "-f", "f32le", "-"], capture_output=True, check=True).stdout
    x = torch.from_numpy(np.frombuffer(raw, "<f4").reshape(-1, 2).T.copy())
    ref = x.mean(0)
    x = (x - ref.mean()) / (ref.std() + 1e-8)
    step = sr * 60
    v, m = [], []
    for i in range(0, x.shape[1], step):               # a minute at a time: this card has 4 GB
        part = x[:, i:i + step]
        if part.shape[1] < sr:
            break
        with torch.no_grad():
            s = apply_model(model, part[None], device=dev, split=True, overlap=0.1, segment=7)[0]
        voc = s[model.sources.index("vocals")].mean(0).cpu().numpy()
        mix = part.mean(0).numpy()
        n = len(voc) // sr
        v += list(np.sqrt((voc[:n * sr].reshape(n, sr) ** 2).mean(1)))
        m += list(np.sqrt((mix[:n * sr].reshape(n, sr) ** 2).mean(1)))
    db = 20 * np.log10((np.array(v) + 1e-6) / (np.array(m) + 1e-6))   # 0 dB: all voice
    name = f.replace("\\", "/").split("/")[-1][:46]
    out[name] = [round(float(q), 1) for q in db]
    print("##", name, dev, len(db), "s; took", round(time.time() - t0), "s; percentiles 10/50/90/99:", np.percentile(db, [10, 50, 90, 99]).round(1), flush=True)
    for i in range(0, len(db), 120):
        print(f"{i:4d}", " ".join(f"{q:4.0f}" for q in [db[j:j + 5].max() for j in range(i, min(i + 120, len(db)), 5)]), flush=True)
json.dump(out, open(sys.argv[1], "w"))
