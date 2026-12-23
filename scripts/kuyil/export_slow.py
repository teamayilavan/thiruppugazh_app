"""Re-exports Kuyil's acoustic model with per-token duration control.
usage: export_slow.py KUYIL_REPO RELEASE_DIR OUT.onnx"""
import sys
from pathlib import Path
sys.path.append(sys.argv[1])
import torch, numpy as np, onnx, onnxruntime as ort
import export_onnx as X
from frontend import phonemize
src = Path(X.__file__).read_text(encoding="utf-8")
def sub(a, b):
    global src
    assert src.count(a) == 1, a
    src = src.replace(a, b)
sub("def forward(self, tokens: torch.Tensor, voice: torch.Tensor):",
    "def forward(self, tokens, voice, stretch, floor):")
sub("d = torch.round(torch.exp(logd[0]) - 1.0)", "d = torch.round((torch.exp(logd[0]) - 1.0) * stretch[0])")
sub("        # Length regulator & PiVo timing signals\n",
    "        d = torch.maximum(d, floor[0])\n        # Length regulator & PiVo timing signals\n")
ns = {"__name__": "patched"}
exec(compile(src, "patched", "exec"), ns)
model, ck = ns["load_kuyil"](Path(sys.argv[2]))
w = ns["KuyilOnnxWrapper"](model).eval()
def ids(t): return [ck["symbols"].index(p) for p in ["<bos>"] + phonemize(t) + ["<eos>"]]
x = torch.tensor([ids("வணக்கம், நான் குயில்.")])
one, zero = torch.ones(x.shape), torch.zeros(x.shape, dtype=torch.int64)
torch.onnx.export(w, (x, torch.tensor([0]), one * 1.3, zero + 1), sys.argv[3], opset_version=17,
    input_names=["tokens", "voice", "stretch", "floor"], output_names=["features", "durations"],
    dynamic_axes={"tokens": {1: "n"}, "stretch": {1: "n"}, "floor": {1: "n"}, "features": {1: "f"}, "durations": {1: "n"}}, dynamo=False)
onnx.checker.check_model(onnx.load(sys.argv[3]))
a = ort.InferenceSession(sys.argv[3]); b = ort.InferenceSession(str(Path(sys.argv[2]) / "onnx/kuyil_acoustic.onnx"))
for t in ["வணக்கம்", "வண் சிவ ஞான, வடிவாகி", "தமிழ் மொழி இனிமையானது, உலகின் தொன்மையான செம்மொழிகளில் ஒன்றாகும்."]:
    for v in (0, 1):
        i = np.array([ids(t)]); f = {"tokens": i, "voice": np.array([v])}
        p = a.run(None, {**f, "stretch": np.ones(i.shape, np.float32), "floor": np.zeros(i.shape, np.int64)})[0]
        q = b.run(None, f)[0]
        assert p.shape == q.shape; print(v, p.shape, "max diff vs official", np.abs(p - q).max())
