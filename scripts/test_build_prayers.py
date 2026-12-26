import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).parent))

from build_prayers import build, split_into_verses

# Four lines to a verse, two verses.
SONG = [
    "அருவாய் உருவாய்", "உளதாய் இலதாய்", "மருவாய் மலராய்", "மணியாய் ஒளியாய்",
    "கருவாய் உயிராய்", "கதியாய் விதியாய்", "குருவாய் வருவாய்", "அருள்வாய் குகனே",
]


def song(lines=SONG, split=(), tune=4):
    return {"lines": list(lines), "split": list(split), "tune": tune}


def prayer(key="10", lines=SONG[4:], word="அருள்வாய்", source="words", meaning="m"):
    return {
        "key": key,
        "song": int(key.split("-")[0]),
        "title": "t",
        "place": "p",
        "lines": list(lines),
        "word": word,
        "meaning": meaning,
        "lyric_source": source,
    }


def test_verses_are_grouped_as_the_app_groups_them():
    assert split_into_verses(["a", "b", "", "c", "d"], 2) == [["a", "b"], ["c"], ["d"]]
    assert split_into_verses(["a", "b", "c"], 0) == [["a", "b"], ["c"]]


def test_prayer_maps_to_the_verse_it_is_in():
    [out] = build([prayer()], {10: song()}, {})
    assert (out["first_verse"], out["last_verse"]) == (1, 1)
    assert out["lines"] == SONG[4:]


def test_prayer_starting_mid_verse_takes_the_whole_verse():
    [out] = build([prayer(lines=SONG[2:])], {10: song()}, {})
    assert (out["first_verse"], out["last_verse"]) == (0, 1)


def test_word_split_of_the_song_is_used_when_it_matches_better():
    lyrics = ["x" for _ in SONG]
    [out] = build([prayer()], {10: song(lines=lyrics, split=SONG)}, {})
    assert (out["first_verse"], out["last_verse"]) == (1, 1)


def test_unsplit_prayer_takes_its_split_lines_trimmed_the_same_way():
    unsplit = [line.replace(" ", "") for line in SONG[6:]]
    splits = {"10": {"lines": SONG[4:], "word": "குகனே"}}
    [out] = build([prayer(lines=unsplit, source="original")], {10: song()}, splits)
    assert out["lines"] == SONG[6:]
    assert out["word"] == "குகனே"


def test_unsplit_prayer_without_a_split_fails():
    with pytest.raises(ValueError, match="10"):
        build([prayer(source="original")], {10: song()}, {})


def test_footnote_stars_and_odd_spaces_are_removed():
    source = prayer(meaning="a**\u00a0b \r\nc *")
    source["place"] = "p\u00a0q*"
    [out] = build([source], {10: song()}, {})
    assert (out["meaning"], out["place"]) == ("a b c", "p q")


def test_letters_missing_from_a_meaning_are_put_back():
    source = prayer(key="607", meaning="குணங்களின் (\nத்வம், ரஜோ)")
    [out] = build([source], {607: song()}, {})
    assert out["meaning"] == "குணங்களின் (ஸத்வம், ரஜோ)"


def test_prayers_not_to_be_used_are_left_out():
    songs = {1329: song(), 1337: song()}
    prayers = [prayer(key="1329"), prayer(key="1337")]
    assert build(prayers, songs, {}) == []


def test_prayer_that_is_not_in_its_song_fails():
    with pytest.raises(ValueError, match="10"):
        build([prayer(lines=["ஞானமும் கல்வியும்"])], {10: song()}, {})
