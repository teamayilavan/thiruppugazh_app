# Marketing v2

Store pictures, posters and videos for the v2 release, in Tamil and English. Everything shows the real app with invented favorites and progress. The v1 material stays in `marketing/`.

| Folder | What | Size |
|---|---|---|
| `store/` | 8 phone screenshots and the banner for Google Play | 1080 x 1920, 1024 x 500 |
| `posters/` | One poster per feature, for feeds | 1080 x 1350 |
| `status/` | The same posters, tall, for WhatsApp Status and Stories | 1080 x 1920 |
| `videos/` | The app video (tall and wide) and four feature reels, each with a `.jpg` cover | 1080 x 1920, 1920 x 1080, 30 fps |
| `share-copy.md` | Words to post with them | |

Use `store/` on Google Play, not `posters/`: Google does not want its badge inside store pictures.

## The look

Bright sun rays, one color per feature, two short lines of headline, a very large real screen with one card lifted out of it, and the peacock reacting. Between video scenes a peacock feather's eye opens onto the next. Music is 120 beats a minute, so a beat is 15 frames and every cut lands on one.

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
```

| File | What |
|---|---|
| `stills.html` | Words, colors and layout of every still picture |
| `video.html` | The videos; add `&play` to its address to watch one in a browser |
| `kit.css`, `kit.js` | What both share: phone, lifted card, rays, peacock |
| `reels.json` | Length and sound cues of each video |
| `music.py` | The music, made from scratch: nothing to license |
| `voice.py`, `speak.dart` | The app's own Listen voice, for the Listen reel |
| `mascot.py` | Large peacock pictures from `Ayilavan_Mascot` |

New screens: `capture/tour.py` photographs a separate demo copy of the app (`org.ayilavan.thiruppugazh.check`) on the emulator, so nobody's real data is touched. Build that copy by adding `applicationIdSuffix = ".check"` to the release build for one build only; do not commit it.
