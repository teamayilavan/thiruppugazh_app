"""Filtered prayers with word-separated (பதம் பிரித்த) lyrics.

Reads `prayers-ta-filtered.json` and writes `prayers-ta-filtered-separated.json`: the same
prayers, with each prayer's lines from `separate.separated` and its asking word as it is
written there. `source` says where the lines came from (mayuragiri, words or original).

Usage (from the repo root):
  python3 scriptures/prayers/scripts/make_separated.py scriptures/prayers
"""
import collections, json, os, sqlite3, sys
sys.path.insert(0, os.path.dirname(__file__))
from separate import separated, asking_word
sys.stdout.reconfigure(encoding="utf-8")

out_dir = sys.argv[1]
db = sqlite3.connect('assets/thiruppugazh.db')
src = json.load(open(os.path.join(out_dir, 'prayers-ta-filtered.json'), encoding='utf-8'))

out, by = [], collections.defaultdict(list)
for p in src:
    lines, source = separated(db, p)
    by[source].append(p['id'])
    out.append(dict(id=p['id'], title=p['title'], place=p['place'],
                    word=asking_word(lines, p['word']), source=source,
                    lines=lines, ta=p['ta']))

json.dump(out, open(os.path.join(out_dir, 'prayers-ta-filtered-separated.json'), 'w',
                    encoding='utf-8'), ensure_ascii=False, indent=0)
print(len(out), 'prayers;', {k: len(v) for k, v in by.items()})
print('from words chunks:', by['words'], '; original lyrics:', by['original'])
