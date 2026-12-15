"""Tests for scripts/build_learning_path.py (run: python -m pytest scripts)."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

import build_learning_path as p  # noqa: E402


def song(sid, place, lines, words):
    return (sid, place, [' '.join(['w'] * words)] * lines)


def test_four_line_songs_come_first_and_long_or_blocked_songs_are_left_out():
    songs = [
        song(1, 'x', 8, 3), song(2, 'x', 4, 4), song(3, 'x', 16, 3),
        song(179, 'x', 8, 3),
    ]
    levels = p.build_levels(songs)
    assert levels[0] == [2]
    ids = [i for level in levels for i in level]
    assert sorted(ids) == [1, 2]


def test_eight_line_songs_group_by_words_then_temple():
    songs = (
        [song(i, 'பொதுப்பாடல்கள்', 8, 3) for i in range(100, 110)]
        + [song(i, 'பழநி', 8, 3) for i in range(200, 210)]
        + [song(i, 'அவிநாசி', 8, 3) for i in range(300, 310)]
        + [song(i, 'பழநி', 8, 5) for i in range(400, 403)]
    )
    levels = p.build_levels(songs)
    assert len(levels) == 1 + sum(p.LEVELS_PER_BAND)
    flat3 = [i for level in levels[1:6] for i in level]
    assert flat3[:10] == list(range(200, 210))        # Arupadai first
    assert flat3[10:20] == list(range(300, 310))      # other temples
    assert flat3[20:] == list(range(100, 110))        # common last


def test_split_evenly_differs_by_at_most_one():
    parts = p.split_evenly(list(range(52)), 5)
    assert [len(x) for x in parts] == [11, 11, 10, 10, 10]
