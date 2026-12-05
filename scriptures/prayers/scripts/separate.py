"""Word-separated (பதம் பிரித்த) lyrics for a prayer.

`separated(db, prayer)` returns the prayer's lyric lines taken from the song's
`mayuragiri_lyrics_separated`, and where that cannot be used, from its `words` chunks or,
last, the original lyric with `......` removed. It also returns which source was used:
'mayuragiri', 'words' or 'original'.

Mayuragiri is matched against the whole song, not line by line: the prayer's span in the
original lyrics (from where its sentence starts to the end of its last line) is aligned
letter by letter to the whole separated text, and that stretch is cut out, snapped to word
boundaries and kept with Mayuragiri's own line breaks. This works when the two texts break
lines differently, and when word separation changes letters (புதையத் -> புதை அத்).
"""
import difflib, json, re

SKIP = set(' \t.-–—,;:!?"\'…()*')
SONG_MIN = 0.8      # whole-song similarity below this: a different song is stored
# Share of the prayer's letters that must be found in the cut. Word separation restores
# letters (சென்றிரந் -> சென்று இரந்து), so a Mayuragiri cut, already checked to be the
# same song, needs less than `words` chunks do.
CUT_COVER_MIN = 0.7
COVER_MIN = 0.85
# The cut may not be much longer than the prayer. A prayer that starts mid-word gains
# that word's start (னெனக்கொரு -> உணர்த்துவன் எனக்கு ஒரு), a lot for a short prayer.
LENGTH_MAX = 1.5


def norm(s):
    """Normalized characters and their raw indices."""
    chars, idx = [], []
    for i, ch in enumerate(s):
        if ch not in SKIP:
            chars.append(ch); idx.append(i)
    return ''.join(chars), idx


def flat(lines):
    """Normalized letters of several lines and the (line, raw index) of each."""
    chars, pos = [], []
    for li, l in enumerate(lines):
        for j, ch in enumerate(l):
            if ch not in SKIP:
                chars.append(ch); pos.append((li, j))
    return ''.join(chars), pos


def covers(orig, new):
    """Share of the original's letters found, in order, in the new text."""
    a = norm(orig)[0]
    sm = difflib.SequenceMatcher(None, a, norm(new)[0], autojunk=False)
    return sum(n for _, _, n in sm.get_matching_blocks()) / max(1, len(a))


def tidy(s):
    s = s.replace('......', ' ').replace('–', ' ').replace('…', ' ').replace('*', ' ')
    s = re.sub(r'\s+', ' ', s).strip()
    return s.rstrip(' .,')


def locate(L, lines):
    """Index of the first lyric line of the prayer in L, and whether it starts mid-line."""
    n = len(lines)
    for e in range(n - 1, len(L)):
        s = e - n + 1
        if L[s + 1:e + 1] == lines[1:] and L[s].endswith(lines[0]):
            return s, L[s] != lines[0]
    raise ValueError('prayer lines not found')


BREAK = ' –'


def from_mayuragiri(L, s, e, j0, M):
    """Cut the prayer (line s from raw char j0 to the end of line e of L) out of M."""
    a, apos = flat(L)
    b, bpos = flat(M)
    if not b or difflib.SequenceMatcher(None, a, b, autojunk=False).ratio() < SONG_MIN:
        return None
    first = next(k for k, (li, j) in enumerate(apos) if (li, j) >= (s, j0))
    last = max(k for k, (li, _) in enumerate(apos) if li == e)
    blocks = difflib.SequenceMatcher(None, a, b, autojunk=False).get_matching_blocks()

    start = end = None
    for i, j, n in blocks:               # first letter of the prayer, or the next match
        if n and i + n > first:
            start = j + max(0, first - i); break
    for i, j, n in reversed(blocks):     # last letter of the prayer, or the previous match
        if n and i <= last:
            end = j + min(n - 1, last - i); break
    if start is None or end is None or end < start:
        return None

    # A prayer that starts mid-word often starts with a sandhi letter that belongs to the
    # previous word (காரமொ|டாருஞ் = காரம் ஒடு ஆரும்). If the prayer holds at most half of
    # the separated word it starts in, start at the next word; otherwise at this one.
    matched = {j + k for i, j, n in blocks for k in range(n) if first <= i + k <= last}
    ws = start
    while ws > 0 and bpos[ws - 1][0] == bpos[start][0] and \
            not any(c in BREAK for c in M[bpos[start][0]][bpos[ws - 1][1]:bpos[ws][1]]):
        ws -= 1
    we = start
    while we + 1 < len(bpos) and bpos[we + 1][0] == bpos[start][0] and \
            not any(c in BREAK for c in M[bpos[start][0]][bpos[we][1]:bpos[we + 1][1]]):
        we += 1
    if 2 * sum(k in matched for k in range(start, we + 1)) <= we - ws + 1 and we < end:
        start = we + 1

    (sl, sj), (el, ej) = bpos[start], bpos[end]
    while sj > 0 and M[sl][sj - 1] not in BREAK:          # back to the word's start
        sj -= 1
    while ej + 1 < len(M[el]) and M[el][ej + 1] not in BREAK:  # on to the word's end
        ej += 1
    out = [M[sl][sj:]] + M[sl + 1:el + 1] if sl < el else [M[sl][sj:ej + 1]]
    if sl < el:
        out[-1] = M[el][:ej + 1]
    return out


def from_words(L, s, e, j0, chunks):
    """Fallback: align the song's `words` chunks to the whole song, keep the chunks that
    lie mostly inside the prayer, and put each on the line that holds most of its letters."""
    vstr, vpos = flat(L)
    cstr, cown = [], []
    for ci, t in enumerate(chunks):
        for ch in t:
            if ch not in SKIP:
                cstr.append(ch); cown.append(ci)
    sm = difflib.SequenceMatcher(None, ''.join(cstr), vstr, autojunk=False)
    votes = {}
    for i, j, n in sm.get_matching_blocks():
        for k in range(n):
            votes.setdefault(cown[i + k], []).append(vpos[j + k])
    inside = lambda li, j: (li == s and j >= j0) or s < li <= e
    out = [[] for _ in range(e - s + 1)]
    for ci in sorted(votes):
        ins = [li for li, j in votes[ci] if inside(li, j)]
        if len(ins) * 2 > len(norm(chunks[ci])[0]):
            out[max(set(ins), key=ins.count) - s].append(chunks[ci])
    return [' '.join(x) for x in out]


def good(orig, new):
    o, n = norm(' '.join(orig))[0], norm(' '.join(new))[0]
    return covers(' '.join(orig), ' '.join(new)) >= CUT_COVER_MIN and len(n) <= LENGTH_MAX * len(o)


def separated(db, p):
    ll, ms, ws = db.execute(
        'select lyrics_list, mayuragiri_lyrics_separated, words from songs where id=?',
        (p['id'],)).fetchone()
    L = [l.strip() for l in json.loads(ll) if l.strip()]
    M = [m.strip() for m in json.loads(ms or '[]') if m.strip()]
    s, _ = locate(L, p['lines'])
    e = s + len(p['lines']) - 1
    j0 = len(L[s]) - len(p['lines'][0])

    sep = from_mayuragiri(L, s, e, j0, M) if M else None
    if sep and good(p['lines'], sep):
        return [t for t in map(tidy, sep) if t], 'mayuragiri'
    sep = from_words(L, s, e, j0, json.loads(ws or '[]'))
    # An empty line is a word fragment whose word continues on the next line. If the
    # chunks miss part of any line, keep the original lines rather than mix the two.
    if all(not x or covers(o, x) >= COVER_MIN for o, x in zip(p['lines'], sep)) and any(sep):
        return [t for t in map(tidy, sep) if t], 'words'
    return [t for t in map(tidy, p['lines']) if t], 'original'


BOUND = ('நாளே', 'வேணும்')  # asking words that separation splits off: ஒரு நாளே, தர வேணும்


def asking_word(lines, word):
    """The asking word as written on the last separated line: its last word, with the
    short word before it when separation split one asking word in two."""
    toks = lines[-1].split()
    if len(toks) > 1 and toks[-1] in BOUND and len(toks[-2]) <= 4:
        return toks[-2] + ' ' + toks[-1]
    return toks[-1]
