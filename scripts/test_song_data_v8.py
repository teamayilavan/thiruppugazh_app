"""Tests for scripts/song_data_v8.py (run: python -m pytest scripts)."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

import song_data_v8 as v8  # noqa: E402


def _song(english, tune=3, tamil=2):
    return {
        'tune_list': ['t'] * tune,
        'lyrics_list': ['l'] * tamil,
        'english_lyrics': english,
    }


def test_tune_block_and_header_are_stripped():
    d = _song(['a', 'b', 'c', '', '......... Song .........', '', 'x', 'y'])
    assert v8._english_starts_with_tune(d)
    v8.strip_tune_from_english(d)
    assert d['english_lyrics'] == ['x', 'y']


def test_tune_block_without_header():
    d = _song(['a', 'b', 'c', '', 'x', 'y'])
    v8.strip_tune_from_english(d)
    assert d['english_lyrics'] == ['x', 'y']


def test_already_fixed_song_is_left_alone():
    d = _song(['x', 'y'])
    assert not v8._english_starts_with_tune(d)


def test_header_spellings():
    for h in ['......... Song.........', '.........Song.........', '......... Song .........']:
        assert v8.HEADER.match(h)


def test_added_word_splits_have_one_line_per_sung_line():
    for songs in v8._load(v8.WORD_SPLITS).values():
        for sid, lines in songs.items():
            song = v8._load(v8._song_path(int(sid)))
            assert len(lines) == len(song['lyrics_list']), sid


def test_lost_letters_are_restored_once():
    d = {
        'word_meanings': [{'words': 'x', 'meaning': 'கடந்து \nஹஸ்ராரத்தில்***'}],
        'pathavurai': '... கடந்து \nஹஸ்ராரத்தில்*** ...',
    }
    fixes = v8.LOST_LETTERS[223]
    assert v8.restore_lost_letters(d, fixes)
    assert d['word_meanings'][0]['meaning'] == 'கடந்து ஸஹஸ்ராரத்தில்***'
    assert d['pathavurai'] == '... கடந்து ஸஹஸ்ராரத்தில்*** ...'
    assert not v8.restore_lost_letters(d, fixes)
