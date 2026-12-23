# Listen: the split lyrics read aloud, offline

**Status, 23 December 2026: an experiment**, only on the branch `throwaway/kuyil-tts` (cut from
`feature/learn-and-play` at `5201775`). The owner is trying it on a phone for a few days. Nothing
here is approved for a release.

The goal: read the word-separated (பதம் பிரித்தது) lyrics slowly and steadily, so a devotee can follow.

## What it does

- **Listen** (கேட்க), beside the word-separated lyrics on the song page, opens `ListenScreen`.
- The voice reads line by line; the line and the word being said are marked, and the page follows.
  Tap a line to hear it. Pause, previous line, next line.
- Female or male voice, and three speeds. Both choices are remembered (`listen_voice`,
  `listen_pace`; not in the backup file).
- Pauses when the app goes to the background; written to pause for a call or another player too.
- Android only. Tamil only: with English lyrics selected, the page still shows and reads Tamil.
- The button is hidden for songs with no split lyrics.

## The voice

[Kuyil 1.4M](https://huggingface.co/zhagaramlabs/kuyil-1.4m) by Zhagaram Labs: one small model with
both voices. It predicts 20 numbers for every 10 ms, and PiVo's vocoder turns them into 16 kHz sound.
Both run through ONNX Runtime 1.23.0 on one CPU thread. Nothing is downloaded or sent.

**Speed.** The published model has no speed control, so it was exported again from the same weights
with two extra inputs for each sound: `stretch` (multiplies its length) and `floor` (its shortest
length, in 10 ms frames). At stretch 1 and floor 0 it gives exactly the published model's output.
Vowels are stretched more than consonants, and the floor on a word gap gives a clean silence.

| Speed | Vowels | Consonants | Word gap | At "–" | After a line (a verse: double) |
|---|---|---|---|---|---|
| Steady | 1.3 | 1.15 | 0.12 s | 0.40 s | 0.6 s |
| Slow (default) | 1.6 | 1.25 | 0.20 s | 0.50 s | 0.9 s |
| Very slow | 2.0 | 1.4 | 0.30 s | 0.60 s | 1.2 s |

To tune these, change `SpeechPace` in `lib/speech/spoken_line.dart`; the model need not be rebuilt.

**Reading rules.** "–", "…" and commas are pauses. Letters in brackets, as in சந்த(ம்), are read as
part of the word.

## Where things are

| File | What |
|---|---|
| `lib/speech/tamil_phones.dart` | Tamil spelling to sounds; a port of the Tamil rules in Kuyil's `frontend.py` |
| `lib/speech/spoken_line.dart` | A lyric line made ready for the voice; speeds and voices |
| `lib/speech/speech_engine.dart` | The channel to the native side (`org.ayilavan.thiruppugazh/voice`) |
| `lib/speech/listen_controller.dart` | Plays line after line, makes the next one ahead, tracks the word |
| `lib/ui/screens/listen_screen.dart` | The page |
| `android/.../KuyilVoice.kt` | Runs the models, plays the sound, handles audio focus |
| `android/app/src/main/assets/kuyil/` | The three models (5.8 MB) and their licences |
| `scripts/kuyil/export_slow.py` | Makes `acoustic.onnx` from Kuyil's code and weights |
| `scripts/kuyil/build_phone_fixture.py` | Makes `test/speech/kuyil_phones.json` with Kuyil's own frontend |

Debug builds on this branch have the app id `org.ayilavan.thiruppugazh.tts` and the name
"Thiruppugazh TTS", so they install beside the store app. **Remove that** (`build.gradle.kts` and the
debug manifest) if the feature moves to another branch.

## What was checked

- The Dart sound rules match Kuyil's on all 24,305 distinct split lines; 573 are kept as a test.
- The emulator's sound matches the Python reference on ten clips, in both voices.
- Whisper large-v3-turbo read back five lines of song 100 with 2 to 5% of letters wrong, at normal
  speed and at all three slow speeds. A small test: it shows that slowing does no harm, not that every
  word is right.
- On the emulator (x86): about 0.5 s to make a 3 s line, about 1 s for the first. Both voices, line
  taps, following, the end of a song and pausing in the background work.
- `flutter analyze` clean; 776 tests pass.

**Not checked:** a real phone; a release build (a ProGuard rule was added but never run); a real phone
call; how natural it sounds to a Tamil listener; most songs, by ear.

## Open before any release

1. **The owner's verdict** on pronunciation, voice and speed (list below).
2. **47 songs have no split lyrics** and cannot be read: 1 to 9, 70, 107, 808, 1046, 1048, 1304 to
   1306, 1308, 1310 to 1326, 1328 to 1337, 1339 and 1340. They need a reliable source
   ([`database.md`](database.md), Known Data Issues).
3. **Licence.** The weights are CC BY 4.0, credited on the Credits page. Kuyil's README says IIT
   Madras, whose recordings trained it, has not confirmed this and that a clause on resale is unclear.
4. **App size.** ONNX Runtime adds about 19 MB for a 64-bit phone and the models about 5 MB. A
   build of ONNX Runtime with only the needed operations would be smaller; not tried.
5. **Tamil wording** of the new strings (`listen*`, `creditKuyil*`).

If a sound is wrong everywhere, the rule is in `tamil_phones.dart` (the test then needs an agreed
exception). If only one word is wrong, a small list of respellings would do; there is none yet.

## Phone test notes

Phone and Android version:

- ழ / ள / ல, ற / ர, ண / ன / ந clear?
- Long and short vowels still different when slow?
- Best speed, and best voice:
- Any wait or stutter between lines? Does the marked word keep time, also on Bluetooth?
- Does a phone call pause it?

| Song | Word | What is wrong |
|---|---|---|
| | | |
