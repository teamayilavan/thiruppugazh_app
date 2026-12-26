"""Song data fixes for DB v8 (see docs/data-audit-2026-12-12.md).

Two steps, both idempotent:

  python scripts/song_data_v8.py fix
      Corrects the SOURCES (songs/*.json and
      scripts/output/mayuragiri_lyrics_separated.json). Then rebuild the
      bundled database with scripts/build_db.py.

  python scripts/song_data_v8.py patch OLD_DB NEW_DB
      Diffs the previously released database against the rebuilt one and
      writes assets/song_fixes_v8.json, which the v8 migration applies to
      installed apps. The patch therefore always equals the new bundled DB.

Only wrong or damaged text is fixed here. Anything that needs a reliable
outside source (broken words, missing content) is left alone; wrong word-split
is cleared so the song page hides the section instead of showing another
song's text. Songs in scripts/word_splits.json then get the right word-split.
"""
import json
import re
import sqlite3
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SONGS = ROOT / 'songs'
MAYURAGIRI = ROOT / 'scripts' / 'output' / 'mayuragiri_lyrics_separated.json'
# Word-split for songs that had none, added 2026-12-25. "mayuragiri" is copied
# from the split panel of mayuragiri.com's song pages; "kaumaram" is the split
# in kaumaram.com's word meanings, arranged by hand into the sung lines.
WORD_SPLITS = ROOT / 'scripts' / 'word_splits.json'
# First lines the romanised word-split lost: the scraper dropped the first
# paragraph as the tune, but most English columns have no tune. Added
# 2026-12-26: "mayuragiri" is copied from the site's 2023 pages (Internet
# Archive); "kaumaram" is the words of our own english_words (kaumaram.com's
# word meanings), cut where the sung lines break.
ENGLISH_SPLIT_STARTS = ROOT / 'scripts' / 'english_split_starts.json'
# Whole romanised word-splits for songs that had none, copied 2026-12-26 from
# the split panel of mayuragiri.com's English pages.
ENGLISH_WORD_SPLITS = ROOT / 'scripts' / 'english_word_splits.json'
PATCH_OUT = ROOT / 'assets' / 'song_fixes_v8.json'

# Word-split text that belongs to another song (A1 Tamil, A2 romanised).
CLEAR_TAMIL_SPLIT = [7, 8, 9, 70, 808, 1046, 1048]
CLEAR_ENGLISH_SPLIT = [7, 8, 9, 67, 808, 818, 962, 1048]

# English lyrics that start with the tune pattern (A3).
ENGLISH_TUNE_SONGS = [
    311, 340, 444, 454, 455, 475, 500, 511, 512, 551, 572, 622, 669, 807,
    826, 858, 875, 960, 1018, 1148, 1150, 1153, 1305,
]

PLACEHOLDER_SONGS = range(1335, 1341)  # english_meanings is just "to come"

# Letters missing from the Tamil meanings, mostly the Grantha SA. They are
# missing on kaumaram.com too, the source of the meanings, usually with a line
# break left in their place. Each word was settled on 2026-12-23 from the rest
# of the same Kaumaram page or from Mayuragiri's explanation of the song.
# Song 1009 ("(வசீகரத்) ை") has the same damage but neither site shows the word.
LOST_LETTERS = {
    157: [('ராஜ\n, தாம\nமாகிய', 'ராஜஸ, தாமஸமாகிய')],
    223: [('\nஹஸ்ராரத்தில்', 'ஸஹஸ்ராரத்தில்')],
    274: [('(\nத்வம், ராஜ\nம்', '(ஸத்வம், ராஜஸம்')],
    289: [('தாம\nம் ஆகிய', 'தாமஸம் ஆகிய')],
    437: [('(\nத்வம்', '(ஸத்வம்')],
    556: [('(ர\nா)', '(ரஸா)')],
    561: [('\nஹஸ்ராரப்', 'ஸஹஸ்ராரப்')],
    607: [('(\nத்வம்', '(ஸத்வம்')],
    786: [('(\nஹஸ்ராரத்தில்', '(ஸஹஸ்ராரத்தில்')],
    792: [('தாம\nம் என்ற', 'தாமஸம் என்ற')],
    795: [('\nாத்வீகம், ராஜ\nம்', 'ஸாத்வீகம், ராஜஸம்')],
    851: [('\nஞ்சித வினை', 'ஸஞ்சித வினை')],
    985: [('\nஹஸ்ரார*', 'ஸஹஸ்ரார*')],
    994: [('\nப்த மாதாக்களும்', 'ஸப்த மாதாக்களும்')],
    1016: [('(\nத்வம், ரஜோ, தாம\nம்', '(ஸத்வம், ரஜோ, தாமஸம்')],
    1047: [('\nாரியையோ', 'சரியையோ')],
    1053: [('ஆதிே\nஷன்', 'ஆதிசேஷன்')],
    1124: [('கரணங்களும், த்வம்', 'கரணங்களும், ஸத்வம்')],
    1313: [('\nஹஸ்ராரம் -', 'ஸஹஸ்ராரம் -')],
    1318: [('(\n+அகம்)', '(சஹ் + அகம்)')],
}

# The same loss in the lyrics of 179 ("sAmee" in the English lyrics and in both
# of Mayuragiri's word-splits).
LOST_IN_LYRICS = {179: ('\nாமீ', 'ஸாமீ')}

NBSP = '\xa0'
HEADER = re.compile(r'^\.{3,}\s*Song\s*\.{3,}$')


def _load(path: Path):
    return json.loads(path.read_text(encoding='utf-8'))


def _song_path(song_id: int) -> Path:
    return SONGS / f'{song_id:04d}.json'


def _write_song(path: Path, data: dict, original: str) -> None:
    text = json.dumps(data, ensure_ascii=False, indent=4)
    if original.endswith('\n'):
        text += '\n'
    path.write_text(text, encoding='utf-8', newline='')


def strip_tune_from_english(data: dict) -> None:
    """A3: drop the tune pattern and the "...... Song ......" header."""
    lines = data['english_lyrics']
    rest = lines[len(data['tune_list']):]
    while rest and (rest[0] == '' or HEADER.match(rest[0].strip())):
        rest = rest[1:]
    data['english_lyrics'] = rest


def restore_lost_letters(data: dict, fixes: list) -> bool:
    """Puts missing letters back in the Tamil meanings. True if any changed."""
    changed = False
    for damaged, right in fixes:
        for item in data.get('word_meanings', []):
            if damaged in item.get('meaning', ''):
                item['meaning'] = item['meaning'].replace(damaged, right)
                changed = True
        if damaged in data.get('pathavurai', ''):
            data['pathavurai'] = data['pathavurai'].replace(damaged, right)
            changed = True
    return changed


def restore_in_lyrics(data: dict, damaged: str, right: str) -> bool:
    """Puts a missing letter back in the lyrics and the word list."""
    def fix(text):
        return text.replace('\r', '').replace(damaged, right)

    if damaged not in data['lyrics'].replace('\r', ''):
        return False
    data['lyrics'] = fix(data['lyrics'])
    data['lyrics_list'] = [fix(x) for x in data['lyrics_list']]
    data['patham'] = [fix(x) for x in data['patham']]
    for item in data['word_meanings']:
        item['words'] = fix(item['words'])
    return True


def fix_song_files() -> dict:
    changed = {}
    for path in sorted(SONGS.glob('*.json')):
        raw = path.read_text(encoding='utf-8')
        data = json.loads(raw)
        sid = int(data['kaumaram_id'])
        notes = []

        # A3: tune pattern at the start of the English lyrics (idempotent:
        # once stripped, the line counts no longer match).
        if sid in ENGLISH_TUNE_SONGS and _english_starts_with_tune(data):
            strip_tune_from_english(data)
            notes.append('english tune')

        # A4: placeholder English meaning.
        if sid in PLACEHOLDER_SONGS:
            em = data.get('english_meanings') or []
            if em and all(x.get('word') == 'to come' for x in em):
                data['english_meanings'] = []
                notes.append('placeholder')

        if restore_lost_letters(data, LOST_LETTERS.get(sid, [])):
            notes.append('lost letters')
        if sid in LOST_IN_LYRICS and restore_in_lyrics(data, *LOST_IN_LYRICS[sid]):
            notes.append('lost letter in lyrics')

        # Stray carriage returns (invisible) in the word list and meanings.
        for item in data.get('word_meanings', []):
            for k in ('words', 'meaning'):
                if '\r' in item.get(k, ''):
                    item[k] = item[k].replace('\r', '')
                    notes.append('cr')
        if '\r' in data.get('pathavurai', ''):
            data['pathavurai'] = data['pathavurai'].replace('\r', '')
        if data.get('patham') and any('\r' in x for x in data['patham']):
            data['patham'] = [x.replace('\r', '') for x in data['patham']]

        # Non-breaking spaces in the place, and the footnote star on one of
        # the two Virinjipuram spellings.
        place = data.get('place', '')
        fixed = place.replace(NBSP, ' ')
        if fixed.startswith('விரிஞ்சிபுரம்'):
            fixed = fixed.rstrip('*')
            venue = data.get('english_venue') or ''
            if venue.endswith('*'):
                data['english_venue'] = venue.rstrip('*')
        if fixed != place:
            data['place'] = fixed
            notes.append('place')

        if notes:
            _write_song(path, data, raw)
            changed[sid] = notes
    return changed


def _english_starts_with_tune(data: dict) -> bool:
    """True while the English lyrics still carry the tune block.

    Compares the count of non-empty lyric lines with the Tamil lyrics: the
    tune block is the surplus at the front.
    """
    lines = [x for x in data.get('english_lyrics') or [] if x != '']
    tamil = data.get('lyrics_list') or []
    tune = data.get('tune_list') or []
    header = [x for x in lines if HEADER.match(x.strip())]
    return len(lines) - len(header) == len(tamil) + len(tune)


def add_missing_start(lines: list, start: list) -> list:
    """[lines] with [start] in front, unless it is already there."""
    return lines if lines[:len(start)] == start else start + lines


def fix_mayuragiri() -> dict:
    raw = MAYURAGIRI.read_text(encoding='utf-8', newline='')
    data = json.loads(raw)
    changed = {}

    def note(sid, what):
        changed.setdefault(sid, []).append(what)

    for sid in CLEAR_TAMIL_SPLIT:
        entry = data.get(str(sid))
        if entry and 'lyrics_separated' in entry:
            del entry['lyrics_separated']
            note(sid, 'clear tamil split')
    for sid in CLEAR_ENGLISH_SPLIT:
        entry = data.get(str(sid))
        if entry and 'english_lyrics_separated' in entry:
            del entry['english_lyrics_separated']
            note(sid, 'clear english split')
    for source, songs in _load(WORD_SPLITS).items():
        for sid, lines in songs.items():
            entry = data.setdefault(sid, {})
            entry['lyrics_separated'] = lines
            entry['lyrics_separated_source'] = source
            note(int(sid), f'word-split from {source}')
    for sid, lines in _load(ENGLISH_WORD_SPLITS).items():
        entry = data.setdefault(sid, {})
        if entry.get('english_lyrics_separated') != lines:
            entry['english_lyrics_separated'] = list(lines)
            note(int(sid), 'english word-split from mayuragiri')
    for source, songs in _load(ENGLISH_SPLIT_STARTS).items():
        for sid, start in songs.items():
            lines = data[sid]['english_lyrics_separated']
            whole = add_missing_start(lines, start)
            if whole != lines:
                data[sid]['english_lyrics_separated'] = whole
                note(int(sid), f'first lines from {source}')
    # An entry with nothing left to show is removed.
    for sid in list(data):
        e = data[sid]
        if not e.get('lyrics_separated') and not e.get('english_lyrics_separated'):
            del data[sid]
            note(int(sid), 'entry removed')

    # Stray text and footnote marks.
    for sid, entry in data.items():
        for field in ('lyrics_separated', 'english_lyrics_separated'):
            lines = entry.get(field)
            if not lines:
                continue
            out = []
            for line in lines:
                new = line
                if sid == '786':
                    new = re.sub(r'\s*call Giri$', '', new)
                if sid == '939' and field.startswith('english'):
                    # Tamil on Mayuragiri's page; from our english_words.
                    new = re.sub(r'^பயிரவி .*$',
                                 'payiravi aruL pattAliyUr varu – perumALE.', new)
                if sid == '1068':
                    new = re.sub(r'\.x$', '', new)
                new = new.replace('*', '')  # footnote marks
                if new != line:
                    note(int(sid), 'clean line')
                out.append(new)
            entry[field] = out

    if changed:
        text = json.dumps(data, ensure_ascii=False, indent=2).replace('\n', '\r\n')
        MAYURAGIRI.write_text(text, encoding='utf-8', newline='')
    return changed


def _differences(old_db: str, new_db: str):
    old = sqlite3.connect(old_db)
    new = sqlite3.connect(new_db)
    old.row_factory = new.row_factory = sqlite3.Row
    skip = {'id', 'is_favorite'}
    songs = {}
    old_rows = {r['id']: r for r in old.execute('SELECT * FROM songs')}
    for r in new.execute('SELECT * FROM songs'):
        before = old_rows.get(r['id'])
        if before is None:
            continue
        diff = {k: r[k] for k in r.keys() if k not in skip and r[k] != before[k]}
        if diff:
            songs[str(r['id'])] = diff

    renames = {}
    for r in new.execute('SELECT id, place FROM songs'):
        before = old_rows.get(r['id'])
        if before and before['place'] != r['place'] and before['place']:
            renames[before['place']] = r['place']
    english = {
        r['name']: r['english_name']
        for r in new.execute('SELECT name, english_name FROM temples')
    }
    temples = [
        {'from': a, 'to': b, 'english_name': english.get(b)}
        for a, b in sorted(renames.items())
    ]
    return songs, temples


def write_patch(old_db: str, new_db: str) -> None:
    songs, temples = _differences(old_db, new_db)
    PATCH_OUT.write_text(
        json.dumps({'songs': songs, 'temples': temples}, ensure_ascii=False, indent=2),
        encoding='utf-8',
    )
    print(f'v8 patch: {len(songs)} songs, {len(temples)} temple renames -> {PATCH_OUT}')


if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    if len(sys.argv) >= 2 and sys.argv[1] == 'fix':
        a = fix_song_files()
        b = fix_mayuragiri()
        print(f'song files changed: {len(a)}; word-split entries changed: {len(b)}')
    elif len(sys.argv) == 4 and sys.argv[1] == 'patch':
        write_patch(sys.argv[2], sys.argv[3])
    else:
        print(__doc__)
        sys.exit(2)
