"""Writes what Kuyil's own frontend says for the word-separated lyric lines, to check the Dart port.

    python scripts/kuyil/build_phone_fixture.py KUYIL_REPO assets/thiruppugazh.db OUT.json [EVERY]

EVERY keeps one line in that many (plus every line with an unusual mark); 1 keeps all of them.
Needs `cmudict` and `uraikal` (Kuyil's own requirements).
"""
import json, re, sqlite3, sys
sys.path.append(sys.argv[1])
from frontend import phonemize

def clean(line):
    line = re.sub(r"[()\u200b-\u200d\ufeff]", "", line)
    line = re.sub(r"[–—….,;:]+", ",", line)
    line = re.sub(r"[^\u0b80-\u0bff,?!]+", " ", line)
    line = re.sub(r"\s*([,?!])[\s,?!]*", r"\1 ", line)  # marks together are one pause
    return line.strip(" ,")

every = int(sys.argv[4]) if len(sys.argv) > 4 else 48
out, n = {}, 0
for (raw,) in sqlite3.connect(sys.argv[2]).execute("select mayuragiri_lyrics_separated from songs order by id"):
    for line in json.loads(raw or "[]"):
        n += 1
        if n % every == 0 or re.search(r"[^\u0b80-\u0bff\s()–.]", line):
            out[line] = " ".join(phonemize(clean(line)))
json.dump(out, open(sys.argv[3], "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=0)
print(n, "lines,", len(out), "kept")
