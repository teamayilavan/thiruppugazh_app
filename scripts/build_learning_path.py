"""Builds assets/learning_path.json: the named levels of the Learning path.

Owner's rule (18 December 2026): every song of 8 lines or fewer (110 songs),
in these groups, in this order: Vinayagar Thuthi (the Vinayagar song), the
4-line songs, then the other 8-line songs as Arupadai Veedu, the Pancha Bootha
Sthalams of Shiva, other temples and common songs. A group of more than 10
songs is split into parts of nearly equal size.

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
# A group with more songs than this is split into parts.
MAX_PART = 10
# Both lists are in their traditional order, which is the order of the songs.
ARUPADAI = [
    'திருப்பரங்குன்றம்', 'திருச்செந்தூர்', 'பழநி', 'சுவாமிமலை',
    'திருத்தணிகை', 'பழமுதிர்ச்சோலை',
]
# Earth, water, fire, air, ether.
PANCHA_BOOTHA = [
    'காஞ்சீபுரம்', 'திருவானைக்கா', 'திருவருணை', 'திருக்காளத்தி', 'சிதம்பரம்',
]
VINAYAGAR = 'விநாயகர்'
COMMON = 'பொதுப்பாடல்கள்'
# The order of the levels. The app names each group (lib/l10n).
GROUPS = [
    'vinayagar', 'fourLines', 'arupadai', 'panchaBootha', 'sthalam', 'pothu',
]
# Damaged text; the app does not let these be learned.
BLOCKLIST = {179, 834, 985, 1305}


def group_of(place: str, line_count: int) -> str:
    if place == VINAYAGAR:
        return 'vinayagar'
    if line_count <= 4:
        return 'fourLines'
    if place in ARUPADAI:
        return 'arupadai'
    if place in PANCHA_BOOTHA:
        return 'panchaBootha'
    return 'pothu' if place == COMMON else 'sthalam'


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
    """songs: (id, place, lyric lines). Returns the levels in order."""
    grouped = {name: [] for name in GROUPS}
    for sid, place, lines in songs:
        if 0 < len(lines) <= MAX_LINES and sid not in BLOCKLIST:
            # Temple by temple where the temples have an order of their own,
            # else easiest (fewest words per line) first.
            temple = next((order.index(place)
                           for order in (ARUPADAI, PANCHA_BOOTHA)
                           if place in order), 0)
            grouped[group_of(place, len(lines))].append(
                ((temple, words_per_line(lines), sid), sid))

    levels = []
    for name in GROUPS:
        ids = [sid for _, sid in sorted(grouped[name])]
        if not ids:
            continue
        parts = split_evenly(ids, -(-len(ids) // MAX_PART))
        levels += [{'group': name, 'part': n, 'songs': part}
                   for n, part in enumerate(parts, 1)]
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
    total = sum(len(level['songs']) for level in levels)
    print(f'{len(levels)} levels, {total} songs -> {OUT}')
    for n, level in enumerate(levels, 1):
        print(n, level['group'], level['part'], len(level['songs']), level['songs'])


if __name__ == '__main__':
    main()
