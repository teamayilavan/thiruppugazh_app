# அருணகிரிநாதரின் வேண்டுதல்கள் (Arunagirinathar's prayers)

The prayers Arunagirinathar makes to Lord Muruga in the Thiruppugazh, taken from the
app's bundled song database (`assets/thiruppugazh.db`). In most songs the first half ends
with a request: அருள்வாயே, தருவாயே, தாராய், வரவேணும், ஆள்வாய், …ஒருநாளே and similar.

Each prayer is the **complete sentence** that ends in the asking word, starting where
that sentence starts (sometimes mid-line), with its Tamil meaning. One prayer per page.

| File | What it is |
|---|---|
| `Arunagirinathar-Prayers-Tamil.pdf` | All 777 prayers from 765 songs |
| `Arunagirinathar-Prayers-Tamil-Filtered.pdf` | 431 prayers from 420 songs, without the courtesan/lust ones, with word-separated (பதம் பிரித்த) lyrics |
| `Arunagirinathar-Prayers-Tamil-Short.pdf` | 140 short prayers (fewer than 6 lines) from the filtered set, word-separated lyrics and meaning, plain text |
| `prayers-short.typ`, `prayers-ta-short.json` | Layout and data for the short PDF |
| `removed.txt` | The 346 prayers left out of the filtered copy (song, title, place, word) |
| `prayers.typ` | Typst layout for both PDFs |
| `prayers-ta.json`, `prayers-ta-filtered.json` | The prayers with their original lyrics; the full PDF is built from the first |
| `prayers-ta-filtered-separated.json` | The filtered prayers with word-separated lyrics; the filtered PDF is built from it |
| `scripts/` | The extraction pipeline |

## How the prayers were found

1. `extract.py`: groups lyrics into verses with the same rule as `splitIntoVerses`
   (lines per verse = tune length) and keeps verses, other than the last, whose final word
   is a petition form.
2. `sentences.py`: aligns the stored word-by-word meanings to the lyric text and walks
   back to the previous full stop in the meaning, so the lyric runs from the start of the
   sentence to the asking word. It drops "-வாய்" endings that are vocatives ("O You who
   gave…"), not requests. Songs 1329, 1330, 1331 and 1338 have no stored meaning, so their
   sentence starts at the beginning of the song (1329: after the previous question).
3. `filter_women.py`: removes prayers about courtesans and women's beauty (Tamil and
   English keywords plus hand-checked overrides). Bridal-mysticism (நாயகி பாவம்) prayers,
   Valli and Devayanai, family and deathbed scenes, and one-word mentions in a list of
   attachments are kept.
4. `make_data.py`: writes the JSON files and `removed.txt`.
5. `make_separated.py` (with `separate.py`): gives each filtered prayer word-separated
   lines from `mayuragiri_lyrics_separated`. The prayer's span in the original lyrics is
   aligned letter by letter to the song's whole separated text and cut out at word
   boundaries, keeping Mayuragiri's line breaks. A prayer that starts mid-word starts at
   the separated word it mostly belongs to (`காரமொ|டாருஞ்` gives `ஆரும்`). Letters
   restored for metre, like `(ம்)`, are kept and shown grey. The asking word is marked
   as it is written there (`றருள்வாயே` becomes `அருள்வாயே`).
   - 416 prayers use Mayuragiri. How much a song is split depends on Mayuragiri's text:
     most are fully separated, some only at the metre breaks (447, 306). Song 1241 ends in
     `வரவேணும` as Mayuragiri has it.
   - 3 use the app's `words` chunks: 1304, 1305, 1318.
   - 12 keep the original lyric with `......` removed. Mayuragiri has no text for 3, 6,
     1313, 1321, 1325, 1329, 1330, 1335 and 1337, and stores a different song under 8, 70
     and 1048.
6. `make_short.py`: takes the filtered prayers of fewer than 6 lines that have a meaning
   and do not start mid-word, with their word-separated lines.

## Rebuild

```sh
W=$(mktemp -d)
python3 scriptures/prayers/scripts/extract.py $W/prayers.json
python3 scriptures/prayers/scripts/sentences.py $W
python3 scriptures/prayers/scripts/make_data.py $W scriptures/prayers
cd scriptures/prayers
typst compile prayers.typ Arunagirinathar-Prayers-Tamil.pdf
cd ../..
python3 scriptures/prayers/scripts/make_separated.py scriptures/prayers
python3 scriptures/prayers/scripts/make_short.py scriptures/prayers
cd scriptures/prayers
typst compile --input data=prayers-ta-filtered-separated.json prayers.typ Arunagirinathar-Prayers-Tamil-Filtered.pdf
typst compile prayers-short.typ Arunagirinathar-Prayers-Tamil-Short.pdf
```

Run the Python steps from the repo root (on Windows, with `PYTHONUTF8=1`). Typst needs
the Lohit Tamil font; if it is not installed, unpack Ubuntu's `fonts-lohit-taml` package
and pass its folder with `--font-path`. Without it Typst silently falls back to another
font.
