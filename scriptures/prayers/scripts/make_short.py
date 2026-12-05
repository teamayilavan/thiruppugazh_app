"""Short prayers (fewer than 6 lines), with word-separated (பதம் பிரித்த) lyrics.

Takes the filtered prayers with fewer than 6 lines that have a stored meaning and do not
start mid-word, and writes them with their word-separated lines from
`prayers-ta-filtered-separated.json` (run `make_separated.py` first).

Usage (from the repo root):
  python3 scriptures/prayers/scripts/make_short.py scriptures/prayers
"""
import json, os, sys, unicodedata
sys.stdout.reconfigure(encoding="utf-8")

out_dir = sys.argv[1]
load = lambda f: json.load(open(os.path.join(out_dir, f), encoding='utf-8'))
src = load('prayers-ta-filtered.json')
sep = load('prayers-ta-filtered-separated.json')
assert [p['id'] for p in src] == [p['id'] for p in sep]

NO_START = set('னறணழளங')


def mid_word(line):
    ch = line.strip()[0]
    return ch in NO_START or unicodedata.category(ch) in ('Mn', 'Mc')


out = [dict(id=q['id'], title=q['title'], place=q['place'], word=q['word'],
            separated=q['source'] != 'original', lines=q['lines'], ta=q['ta'])
       for p, q in zip(src, sep)
       if len(p['lines']) < 6 and p['ta'] and not mid_word(p['lines'][0])]

json.dump(out, open(os.path.join(out_dir, 'prayers-ta-short.json'), 'w', encoding='utf-8'),
          ensure_ascii=False, indent=0)
print(len(out), 'prayers; original lyrics:', [e['id'] for e in out if not e['separated']])
