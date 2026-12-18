"""Tests for scripts/build_learning_path.py (run: python -m pytest scripts)."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

import build_learning_path as p  # noqa: E402


def song(sid, place, lines, words):
    return (sid, place, [' '.join(['w'] * words)] * lines)


def ids(levels, group):
    return [i for x in levels if x['group'] == group for i in x['songs']]


def test_long_and_blocked_songs_are_left_out():
    songs = [
        song(1, 'x', 8, 3), song(2, 'x', 4, 4), song(3, 'x', 16, 3),
        song(179, 'x', 8, 3),
    ]
    levels = p.build_levels(songs)
    assert sorted(i for x in levels for i in x['songs']) == [1, 2]


def test_groups_come_in_the_owners_order():
    songs = [
        song(1, p.COMMON, 8, 3), song(2, 'x', 8, 3), song(3, 'சிதம்பரம்', 8, 3),
        song(4, 'பழநி', 8, 3), song(5, 'பழநி', 4, 3), song(6, p.VINAYAGAR, 8, 3),
    ]
    levels = p.build_levels(songs)
    assert [x['group'] for x in levels] == p.GROUPS
    assert [x['songs'] for x in levels] == [[6], [5], [4], [3], [2], [1]]


def test_temples_keep_their_order_then_easiest_first():
    songs = [
        song(1, 'பழநி', 8, 3), song(2, 'திருச்செந்தூர்', 8, 5),
        song(3, 'திருச்செந்தூர்', 8, 4), song(4, 'x', 8, 5), song(5, 'y', 8, 3),
    ]
    levels = p.build_levels(songs)
    assert ids(levels, 'arupadai') == [3, 2, 1]
    assert ids(levels, 'sthalam') == [5, 4]


def test_a_group_over_ten_songs_is_split_evenly_into_parts():
    songs = [song(i, p.COMMON, 8, 3) for i in range(100, 134)]
    levels = p.build_levels(songs)
    assert [x['part'] for x in levels] == [1, 2, 3, 4]
    assert [len(x['songs']) for x in levels] == [9, 9, 8, 8]
