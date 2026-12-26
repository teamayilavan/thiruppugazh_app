# Marketing v2

Store pictures, posters and videos for the v2 release, in Tamil and English. Everything shows the real app with invented favorites and progress. The v1 material stays in `marketing/`.

| Folder | What | Size |
|---|---|---|
| `store/` | 8 phone screenshots and the banner for Google Play | 1080 x 1920, 1024 x 500 |
| `posters/` | One poster per feature, for feeds | 1080 x 1350 |
| `status/` | The same posters, tall, for WhatsApp Status and Stories | 1080 x 1920 |
| `videos/` | The app video (tall and wide) and eight feature reels: `quiz`, `listen`, `learn`, `search`, `lists` (favorites and categories), `marks` (highlights, notes, links), `home` (recent, random, temples), `tools` (everything on the song page), each with a `.jpg` cover | 1080 x 1920, 1920 x 1080, 30 fps |
| `share-copy.md` | Words to post with them | |
| `posting-calendar.pdf`, `.xlsx` | What to post when, from the day v2 is live | A5 |
| `Thiruppugazh v2 marketing/` | Everything above in one folder for Google Drive, a numbered folder per post. A copy, not in git: make it with `make_calendar.py` | |

Use `store/` on Google Play, not `posters/`: Google does not want its badge inside store pictures.

## The look

Bright sun rays, one color per feature, two short lines of headline, a very large real screen with one card lifted out of it, and the peacock reacting. Between video scenes a peacock feather's eye opens onto the next.

The videos are calm on purpose (owner's review, 25 December 2026): four to five seconds a feature, headline first, then the card, and time to read both. `SLOW` in `video.html` sets how slowly things move.

On tall videos keep everything that matters between y 250 and 1480, and off the right edge below y 1000. Instagram's caption and buttons cover the rest. The peacock stands at the lower left, beside the phone, never at the bottom.

Music is a solo veena improvisation in raga Kiravani by L. Ramakrishnan, recorded at home. It is [CC0 on Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Kiravani-L_Ramakrishnan.ogg), so no credit is needed, but we thank the player in the caption. Each reel uses its own passage.

Check any new music for voices before using it: `python voicecheck.py out.json <file>` (needs demucs). Every number below about -30 means nobody is singing. The first veena track we used had people singing swaras, though its page did not say so. A veena's slides can also read as a voice, so a high number means "listen", not always "singing".

- Claims must be true of the release: check the numbers (1,340 songs, 214 temples, 14 levels, 110 songs).
- Listen *reads* the words; never say it sings. It is on Android only. Its voice must be credited (CC BY 4.0).
- No points, streaks, rankings, urgency, or comparison with other apps.
- The peacock is a young devotee, not Murugan's vahana. Murugan appears only as the app's own picture.

## Making them again

Run in `studio/`. Needs Chrome, Python with Playwright, numpy, scipy and Pillow, and ffmpeg.

```
python stills.py ../store store ta        # also: en; poster, story or wide instead of store
python video.py                           # all videos, or name them: quiz-ta app-en-wide
python video.py --stills <folder> every quiz-ta   # two pictures a second, for checking
python video.py --audio                   # only the sound again
python make_calendar.py 2027-01-05        # calendar and Google Drive folder, for that release day
```

| File | What |
|---|---|
| `stills.html` | Words, colors and layout of every still picture |
| `video.html` | The videos; add `&play` to its address to watch one in a browser |
| `kit.css`, `kit.js` | What both share: phone, lifted card, rays, peacock |
| `reels.json` | Length, music passage and sound cues of each video |
| `music.py` | The sound: a passage of the veena recording in `audio/`, soft effects, and the voice |
| `voicecheck.py` | Finds singing or speech in a recording |
| `voice.py`, `speak.dart` | The app's own Listen voice, for the Listen reel |
| `mascot.py` | Large peacock pictures from `Ayilavan_Mascot` |

New screens: `capture/tour.py` photographs a separate demo copy of the app (`org.ayilavan.thiruppugazh.check`) on the emulator, so nobody's real data is touched. Build that copy by adding `applicationIdSuffix = ".check"` to the release build for one build only; do not commit it.
