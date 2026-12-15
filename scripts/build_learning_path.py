"""Builds assets/learning_path.json: the 12 levels of the Learning path.

Owner's rule (15 December 2026): every song of 8 lines or fewer (110 songs),
shortest first, in 12 levels. Level 1 is the 4-line songs. The 8-line songs
are grouped by average words per line (2-3, then 4, then 5 or more) and,
within each group, ordered Arupadai Veedu first, then other temples, then
common songs, and cut into levels of about 8 to 11 songs (5, 3 and 3 levels).

Songs with a weak spot are included on purpose, to be fixed later: no word
list or meanings (1328, 1329, 1330, 1332, 1333) or no clean word-split
(3, 107, 1247, 1304, 1337). See docs/learning-path.md.

    python scripts/build_learning_path.py
"""
import json
import sqlite3
import statistics
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DB = ROOT / 'assets' / 'thiruppugazh.db'
OUT = ROOT / 'assets' / 'learning_path.json'

MAX_LINES = 8
# Levels for the 8-line songs, per words-per-line band (2-3, 4, 5+).
LEVELS_PER_BAND = [5, 3, 3]
ARUPADAI = [
    'திருப்பரங்குன்றம்', 'திருச்செந்தூர்', 'பழநி', 'சுவாமிமலை',
    'திருத்தணிகை', 'பழமுதிர்ச்சோலை',
]
COMMON = 'பொதுப்பாடல்கள்'
# Damaged text; the app does not let these be learned.
BLOCKLIST = {179, 834, 985, 1305}


def group(place: str) -> int:
    if place in ARUPADAI:
        return 0
    return 2 if place == COMMON else 1


def band(avg_words: float) -> int:
    return 0 if avg_words <= 3.5 else (1 if avg_words <= 4.5 else 2)


def words_per_line(lines: list) -> float:
    counts = [len(x.replace('......', ' ').split()) for x in lines]
    return statistics.mean(counts) if counts else 0.0


def split_evenly(items: list, parts: int) -> list:
    size, extra = divmod(len(items), parts)
    out, start = [], 0
    for i in range(parts):
        end = start + size + (1 if i < extra else 0)
        out.append(items[start:end])
        start = end
    return out


def build_levels(songs: list) -> list:
    """songs: (id, place, lyric lines). Returns the song ids of each level."""
    short = [
        (sid, place, lines, words_per_line(lines))
        for sid, place, lines in songs
        if 0 < len(lines) <= MAX_LINES and sid not in BLOCKLIST
    ]
    four = [s for s in short if len(s[2]) <= 4]
    eight = [s for s in short if len(s[2]) > 4]

    def order(s):
        return (group(s[1]), s[3], s[0])

    levels = [[s[0] for s in sorted(four, key=order)]]
    for i, count in enumerate(LEVELS_PER_BAND):
        in_band = sorted((s for s in eight if band(s[3]) == i), key=order)
        levels += [[s[0] for s in part] for part in split_evenly(in_band, count)]
    return levels


def main() -> None:
    sys.stdout.reconfigure(encoding='utf-8')
    conn = sqlite3.connect(DB)
    songs = [
        (sid, place, json.loads(lines))
        for sid, place, lines in conn.execute(
            'SELECT id, place, lyrics_list FROM songs')
    ]
    levels = build_levels(songs)
    OUT.write_text(
        json.dumps({'levels': levels}, ensure_ascii=False, indent=1) + '\n',
        encoding='utf-8',
    )
    print(f'{len(levels)} levels, {sum(map(len, levels))} songs -> {OUT}')
    for n, level in enumerate(levels, 1):
        print(n, len(level), level)


if __name__ == '__main__':
    main()
