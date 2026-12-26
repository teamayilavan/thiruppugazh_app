# Listen: the split lyrics read aloud, offline

**Status, 25 December 2026: in `feature/learn-and-play`**, merged from `throwaway/kuyil-tts` after the
owner tried it on a phone and liked it. It is part of version 2.
The licence was checked and settled that day (below).

The goal: read the word-separated (பதம் பிரித்தது) lyrics slowly and steadily, so a devotee can follow.

## What it does

- **Listen** (கேட்க), a raised floating button on the song page, opens
  `ListenScreen`. Discover features has a card for it (Android only).
- The voice reads line by line; the line and the word being said are marked, and the page follows.
  Tap a line to hear it. Pause, previous line, next line.
- Female or male voice, and three speeds. Both choices are remembered (`listen_voice`,
  `listen_pace`; not in the backup file).
- Pauses when the app goes to the background, when another player starts and when headphones are pulled out. During a ringing call or another short sound it waits, then goes on by itself.
- The screen stays on only while a line is being read.
- Android only. The voice speaks Tamil only. With English lyrics selected the page shows the same
  lines in English letters (`listen_lines.dart`): the word-separated English where it is complete,
  else the English lyrics. The words are cut in other places there, so the marked word is found by
  counting vowels. 38 songs have no English that matches line for line; they show Tamil and say so.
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
| Faster | 1.0 | 1.0 | 0.06 s | 0.30 s | 0.4 s |
| Steady (default) | 1.3 | 1.15 | 0.12 s | 0.40 s | 0.6 s |
| Slower | 1.6 | 1.25 | 0.20 s | 0.50 s | 0.9 s |

**Steady level and pace** (26 December 2026). The owner heard the level and the pace wander. On 60
lines of 8 songs in each voice, the model gave lines up to 15 dB apart, and words whose time for a
beat varied by 12 to 14%. Now:

- `steady_sound.dart` brings every line to -18 dB and takes out 70% of a rise or fall inside it.
  Lines measured about 1 dB apart afterwards.
- `SpokenLine.stretch` asks the model for its own timing first (about 4 ms), then brings each word
  most of the way to the same time for a beat: 4 to 5% variation. The overall speed is unchanged.
- The gap between words is now always the one in the table.

Steady became the default on 25 December 2026: on a phone the owner found it slow enough. The old Very
slow (2.0) was removed, and Faster, the voice's own speed, added.

To tune these, change `SpeechPace` in `lib/speech/spoken_line.dart`; the model need not be rebuilt.

**Reading rules.** "–", "…" and commas are pauses. Letters in brackets, as in சந்த(ம்), are read as
part of the word.

## Where things are

| File | What |
|---|---|
| `lib/speech/tamil_phones.dart` | Tamil spelling to sounds; a port of the Tamil rules in Kuyil's `frontend.py` |
| `lib/speech/spoken_line.dart` | A lyric line made ready for the voice; speeds and voices |
| `lib/speech/steady_sound.dart` | Brings every line to the same loudness |
| `lib/speech/listen_lines.dart` | The English letters to show for each line |
| `lib/speech/speech_engine.dart` | The channel to the native side (`org.ayilavan.thiruppugazh/voice`) |
| `lib/speech/listen_controller.dart` | Plays line after line, makes the next one ahead, tracks the word |
| `lib/ui/screens/listen_screen.dart` | The page |
| `android/.../KuyilVoice.kt` | Runs the models, plays the sound, handles audio focus |
| `android/app/src/main/assets/kuyil/` | The three models (5.8 MB) and their licences |
| `scripts/kuyil/export_slow.py` | Makes `acoustic.onnx` from Kuyil's code and weights |
| `scripts/kuyil/build_phone_fixture.py` | Makes `test/speech/kuyil_phones.json` with Kuyil's own frontend |

## What was checked

- The Dart sound rules match Kuyil's on all 24,305 distinct split lines; 573 are kept as a test.
- The emulator's sound matches the Python reference on ten clips, in both voices.
- Whisper large-v3-turbo read back five lines of song 100 with 2 to 5% of letters wrong, at normal
  speed and at the three slow speeds of the time (1.3, 1.6 and 2.0). A small test: it shows that slowing does no harm, not that every
  word is right.
- On the emulator (x86): about 0.5 s to make a 3 s line, about 1 s for the first. Both voices, line
  taps, following, the end of a song and pausing in the background work.
- `flutter analyze` clean; 794 tests pass.

The owner's phone test, 25 December 2026: the voice and the page are good; Steady is slow enough.

In a signed release build on the emulator it plays and marks the words (25 December 2026).

**Not checked:** a real phone call or headphones (both simulated on the emulator, 26 December 2026); most songs, by ear.

## Licence: settled, 25 December 2026

The owner's decision: the app is free with no commercial benefit, and everyone is credited, so Listen
can be released.

- **Recordings:** IndicTTS, IIT Madras. Its [licence](https://www.iitm.ac.in/donlab/indictts/downloads/license.pdf)
  lets derivative works be distributed freely and asks that its copyright notice be kept: it is in
  `assets/kuyil/NOTICE`; do not remove it. SPRING Lab's Tamil copy, which Kuyil used, is tagged CC BY 4.0.
- **Kuyil:** Zhagaram Labs, CC BY 4.0. **PiVo vocoder:** Apache 2.0 and BSD, trained on synthetic voices.
- **If the app or Listen is ever sold,** read clause 2.2 of the IIT Madras licence first: it limits
  what a buyer may do.

## Open before any release

1. **Words that sound wrong**, if any turn up (list below).
2. **14 songs have no split lyrics** and cannot be read: 1305, 1314, 1316, 1318, 1321, 1323, 1325,
   1329 to 1333, 1339 and 1340. No site has a full split for them ([`database.md`](database.md), Known
   Data Issues). 33 others got theirs on 25 December 2026.
3. **App size.** ONNX Runtime adds about 19 MB for a 64-bit phone and the models about 5 MB. A
   build of ONNX Runtime with only the needed operations would be smaller; not tried.
4. **Tamil wording** of the new strings (`listen*`, `creditKuyil*`).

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
