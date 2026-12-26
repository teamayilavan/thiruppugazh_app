"""Tests for scripts/song_data_v8.py (run: python -m pytest scripts)."""
import re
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


def _letters(lines):
    return re.sub('[^a-z]', '', ' '.join(lines).lower())


def test_missing_start_is_added_once():
    whole = v8.add_missing_start(['c'], ['a', 'b'])
    assert whole == ['a', 'b', 'c']
    assert v8.add_missing_start(whole, ['a', 'b']) == whole


def test_romanised_split_has_the_whole_song():
    """The restored first lines spell the first lines of the song."""
    data = v8._load(v8.MAYURAGIRI)
    for songs in v8._load(v8.ENGLISH_SPLIT_STARTS).values():
        for sid, start in songs.items():
            split = data[sid]['english_lyrics_separated']
            assert split[:len(start)] == start, sid
            assert not re.search('[\u0b80-\u0bff]', ' '.join(split)), sid
            assert split[len(start):len(start) * 2] != start, sid
            lyrics = [x for x in v8._load(v8._song_path(int(sid)))['english_lyrics'] if x]
            a, b = _letters(split), _letters(lyrics)
            assert abs(len(a) - len(b)) <= 0.15 * len(b), sid


def test_added_english_splits_have_one_line_per_sung_line():
    starts = v8._load(v8.ENGLISH_SPLIT_STARTS)
    data = v8._load(v8.MAYURAGIRI)
    for sid, lines in v8._load(v8.ENGLISH_WORD_SPLITS).items():
        song = v8._load(v8._song_path(int(sid)))
        assert len(lines) == len(song['lyrics_list']), sid
        assert data[sid]['english_lyrics_separated'] == lines, sid
        assert not any(sid in songs for songs in starts.values()), sid


def test_lost_letter_in_lyrics_is_restored_once():
    d = {
        'lyrics': 'க\nபுகழ் \r\nாமீ நமோநம',
        'lyrics_list': ['க', 'புகழ் \r\nாமீ நமோநம'],
        'patham': ['புகழ் \nாமீ'],
        'word_meanings': [{'words': 'புகழ் \nாமீ', 'meaning': 'm'}],
    }
    assert v8.restore_in_lyrics(d, *v8.LOST_IN_LYRICS[179])
    assert d['lyrics'] == 'க\nபுகழ் ஸாமீ நமோநம'
    assert d['lyrics_list'] == ['க', 'புகழ் ஸாமீ நமோநம']
    assert d['patham'] == ['புகழ் ஸாமீ']
    assert d['word_meanings'][0]['words'] == 'புகழ் ஸாமீ'
    assert not v8.restore_in_lyrics(d, *v8.LOST_IN_LYRICS[179])
