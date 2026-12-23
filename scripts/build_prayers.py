"""Builds assets/prayers.json, the read-only prayer data bundled with the app.

Inputs, all in this repo:
  scriptures/prayers/prayers_v2.json               the master list of prayers
                                                   (copied from the
                                                   thiruppugazh_venduthalgal project)
  scriptures/prayers/word-splits-pending-review.json
                                                   word splits for the prayers whose
                                                   master lines are still unsplit
  assets/thiruppugazh.db + the v5 fixes            the songs as the app holds them

Each prayer is mapped to the verses of its song, so it can be added to
learning. The build fails if a prayer cannot be found in its song.

Run from the repo root: python scripts/build_prayers.py
"""

import json
import re
import sqlite3
import sys
from collections import Counter
from pathlib import Path

from song_data_v8 import LOST_LETTERS

ROOT = Path(__file__).resolve().parent.parent
MASTER = ROOT / "scriptures/prayers/prayers_v2.json"
SPLITS = ROOT / "scriptures/prayers/word-splits-pending-review.json"
DATABASE = ROOT / "assets/thiruppugazh.db"
PATCHES = ["assets/song_restore_v5.json", "assets/song_fixes_v5.json"]
OUTPUT = ROOT / "assets/prayers.json"

# Marked "not to be used" by the owner: 1329 is a fragment, 1337 has a
# courtesan theme that the upstream filter missed.
EXCLUDED = {"1329", "1337"}

# How alike a prayer and the song lines it is matched to must be. Word splits
# change sandhi, so they never match letter for letter.
MIN_SIMILARITY = 0.5


def split_into_verses(lines, tune_length):
    """The same grouping as lib/utils/verses.dart."""
    size = tune_length if tune_length > 0 else 2
    verses, current = [], []
    for i, line in enumerate(lines):
        if line.strip():
            current.append(line.strip())
        if (i + 1) % size == 0:
            if current:
                verses.append(current)
            current = []
    if current:
        verses.append(current)
    return verses


def _pairs(line):
    letters = "".join(c for c in line if "஀" <= c <= "௿")
    return Counter(letters[i : i + 2] for i in range(len(letters) - 1))


def _similarity(a, b):
    first, second = _pairs(a), _pairs(b)
    total = sum(first.values()) + sum(second.values())
    return 2 * sum((first & second).values()) / total if total else 0


def best_window(needle, haystack):
    """Where the lines of [needle] sit in [haystack]: (score, start). Lines are
    compared one for one."""
    best = (0, None)
    for start in range(len(haystack) - len(needle) + 1):
        score = sum(
            _similarity(a, b) for a, b in zip(needle, haystack[start:])
        ) / len(needle)
        if score > best[0]:
            best = (score, start)
    return best


def _locate(lines, song):
    """(score, first_verse, last_verse) of [lines] in [song]."""
    best = (0, None, None)
    for text in (song["lines"], song["split"]):
        verses = split_into_verses(text, song["tune"])
        flat = [line for verse in verses for line in verse]
        verse_of = [i for i, verse in enumerate(verses) for _ in verse]
        score, start = best_window(lines, flat)
        if score > best[0]:
            best = (score, verse_of[start], verse_of[start + len(lines) - 1])
    return best


def clean(text):
    """[text] without footnote stars, line breaks or non-breaking spaces."""
    return re.sub(r"\s+", " ", text.replace("*", "")).strip()


def prayer_meaning(prayer):
    """The meaning, cleaned, with the letters put back as in its song."""
    text = clean(prayer["meaning"])
    for damaged, right in LOST_LETTERS.get(prayer["song"], []):
        # Here the line break left in place of the letter is a space.
        if damaged.startswith("\n"):
            right = " " + right
        text = text.replace(damaged.replace("\n", " "), right)
    return text


def build(prayers, songs, splits):
    out, problems = [], []
    for prayer in prayers:
        key = prayer["key"]
        if key in EXCLUDED:
            continue
        lines, word = prayer["lines"], prayer["word"]
        if prayer["lyric_source"] == "original":
            split = splits.get(key)
            if split is None:
                problems.append(f"{key}: no word split")
                continue
            # The master may have trimmed the prayer; keep the same part of
            # the split.
            _, start = best_window(lines, split["lines"])
            if start is None:
                problems.append(f"{key}: the word split does not match")
                continue
            lines = split["lines"][start : start + len(lines)]
            word = split["word"]

        song = songs.get(prayer["song"])
        score, first, last = _locate(lines, song) if song else (0, None, None)
        if score < MIN_SIMILARITY:
            problems.append(f"{key}: not found in song {prayer['song']} ({score:.2f})")
            continue
        out.append(
            {
                "key": key,
                "song": prayer["song"],
                "title": prayer["title"],
                "place": clean(prayer["place"]),
                "lines": lines,
                "word": word,
                "meaning": prayer_meaning(prayer),
                "first_verse": first,
                "last_verse": last,
            }
        )
    if problems:
        raise ValueError("Prayers that could not be built:\n" + "\n".join(problems))
    return out


def load_songs():
    """The songs as the app holds them: the bundled DB with the v5 patches."""
    columns = ("lyrics_list", "tune_list", "mayuragiri_lyrics_separated")
    db = sqlite3.connect(f"file:{DATABASE.as_posix()}?mode=ro", uri=True)
    rows = {
        row[0]: dict(zip(columns, row[1:]))
        for row in db.execute(f"SELECT id, {', '.join(columns)} FROM songs")
    }
    db.close()
    for name in PATCHES:
        patch = json.loads((ROOT / name).read_text(encoding="utf-8"))
        for key, fields in patch.items():
            row = rows.setdefault(int(key), dict.fromkeys(columns))
            row.update({c: fields[c] for c in columns if c in fields})
    return {
        song_id: {
            "lines": json.loads(row["lyrics_list"] or "[]"),
            "split": json.loads(row["mayuragiri_lyrics_separated"] or "[]"),
            "tune": len(json.loads(row["tune_list"] or "[]")),
        }
        for song_id, row in rows.items()
    }


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    prayers = json.loads(MASTER.read_text(encoding="utf-8"))
    splits = {s["key"]: s for s in json.loads(SPLITS.read_text(encoding="utf-8"))}
    songs = load_songs()
    out = build(prayers, songs, splits)
    OUTPUT.write_text(
        json.dumps(out, ensure_ascii=False, separators=(",", ":")) + "\n",
        encoding="utf-8",
        newline="\n",
    )
    ends = sum(
        p["last_verse"] < len(split_into_verses(songs[p["song"]]["lines"], songs[p["song"]]["tune"]))
        for p in out
    )
    print(f"{len(out)} prayers written ({ends} within their song's verses)")


if __name__ == "__main__":
    main()
