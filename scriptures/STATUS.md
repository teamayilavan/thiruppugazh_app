# Status

**Next session: read `HANDOFF.md` first.** It has the current counts, owner decisions, how to rebuild and re-verify, what is not verified, and the ordered next steps.

**Planned for the app (2026-12-15).** The owner decided the stories go into the app: Learn tab, Scriptures, a list of the 142 stories, the story to read, the songs where it appears, and a link from the song page; with a note that they were written with the help of AI. Plan, decisions and Phase 0 (the content fixes to do here first) are in `docs/scriptures.md` in the app repo. Nothing is built yet; `scriptures/` stays the master copy.

**End of session 2026-11-24.** Everything committed and pushed to `next`. Tamil: 138 of 142 stories (Shiva and Vishnu volumes done this session); four held for owner decisions. HANDOFF section 0 (new items 9-11) lists English fixes the Tamil work found; sections 10, 13 and 14 hold the next-session prompt, the Tamil status and method, and the notes for this Linux machine.

**Tamil: Vishnu volume done (2026-11-24).** 66 more stories (67 of 68 with `avatar-gajendra`); `avatar-pralaya` held for the Markandeya framing decision. 138 of 142 Tamil stories now exist, all passing the checker. Kamban is quoted from the Tamil verses in `vishnu/ramayana-episodes.md`; Alvar openings and song words were checked against the research's Divya Prabandham files, divyaprabandham.koyil.org and the app's lyrics. Review items in `tamil/PILOT-NOTES.md`: the respect-form rule for this volume, two likely citation errors in the English, and "film" wording in 18 English narratives (and their Tamil).

**Tamil: Shiva volume done (2026-11-24).** 18 more stories (19 of 20 with `deeds-kama`); `saints-sambandar` held, since it carries the same impalement paragraph as `sam-jains`. 72 of 142 Tamil stories exist; all pass the checker. Seven Tamil originals were checked against thevaaram.org, the research files and Wikisource this session; the glossary gains 19 rows and loses a wrong "Pazhanam" = Palani mapping. Review items in `tamil/PILOT-NOTES.md`, including a reading of Tevaram 6.38.5 and "film" wording in two English narratives.

**Tamil: Volume IV done (2026-11-23).** 38 more stories (Sambandar, saints, Devi, Ganesha, Tamil lore); `sam-jains` and `d-idumbai` held for owner decisions. 54 of 142 Tamil stories exist; all pass the checker (paragraphs, numbers, glossary forms). Review items in `tamil/PILOT-NOTES.md`, including one inconsistency to decide (respect forms for the Lord in disguise) and a wrong-looking "(Madurai)" in the English of `sam-fever`.

**Tamil: Murugan volume done (2026-11-23).** The other 11 Murugan stories translated (12 of 12 with Valli; 16 Tamil stories in all). Padalam titles and two quoted lines verified against the Project Madurai Kanda Puranam pages; the Tarakan padalam title is still unverified. `glossary_check.py` now also checks each Tamil story against its English (paragraphs and numbers: 0 differences). Notes in `tamil/PILOT-NOTES.md`.

**Tamil pilot (2026-11-23).** Five stories translated into simple modern Tamil (`pdf/narratives-ta/`: Valli, Gajendra, the milk of wisdom, the Sangam patrons, the burning of Kama), about 1,460 words. `glossary_check.py` now also flags non-glossary forms in the Tamil texts (0). Choices for review and findings in `tamil/PILOT-NOTES.md`, including a probable wrong Purananuru number (151 for Kumanan; likely 161, from a mis-numbered Wikisource page), not yet changed.

**Docs refreshed; Tamil edition started (2026-11-23).** `HANDOFF.md` brought up to date: stale "14 of 142" and "not committed" notes removed, sections renumbered (storylines 11, animation 12), next steps rewritten (section 9), new section 13 for the Tamil edition. Owner chose a separate Tamil edition in simple modern prose. **Glossary draft 2** written: `tamil/GLOSSARY.md` (527 rows: names, places, texts, terms), with `scripts/glossary_check.py` checking it against the 142 narratives and the app's Tamil meanings, lyrics and song places (report `tamil/glossary-report.md`). Forms were moved to the songs' usage where it differs (கண்ணன், கயிலை, யமன், சூரபத்மன், கூனி, இரணியன்), and song places follow the app. `tamil/README.md` holds the style guide and the pilot questions.

**All story texts and animation scripts written (2026-11-17).** All 142 book narratives (`pdf/narratives/`, 300-450 words; Mahishasura, Airavata and Jayanta re-written longer from the cached verses) and all 142 animation storylines at script level (`check_storylines.py`: 142 of 142, all script level). Written in parallel from the research digests and the cached texts; corrections found against the texts and the open questions (including three doubtful song assignments: 161, 835, 1325) are in `storylines/REVIEW-NOTES.md`. New: `scripts/make_index.py` + `pdf/index.typ` build `pdf/story-song-index.xlsx` and `.pdf`, the story-song reference for expert verification. Books rebuilt and copied to `D:/thiruppugazh-books/`.

**The books (2026-11-11, end of session).** `scripts/make_pdf.py` + `pdf/book.typ` build *Stories in the Thiruppugazh* with Typst (A4, green theme): four volumes (Vishnu, Shiva, Murugan, the rest) in two editions each (full songs once with cross-references and Tamil meanings; verses only) = 8 PDFs, with a clickable contents page, bookmarks and an index of songs. Story texts live in `pdf/narratives/<slug>.txt`; 14 of 142 are written (all 12 Murugan stories, Gajendra, Mahishasura). Committed and pushed (`b0f0af8`). Copies are in `D:\thiruppugazh-books\`. See `HANDOFF.md` sections 3 to 9.

**Later Kanda Puranam kandams checked (2026-11-11, later session).** Project Madurai has the Mahendra (1-1178), Yuddha (1-2967) and Deva (1-421) kandams; `scripts/parse_kp_pm.py` caches them and `build_new_sets.py` checks 25 new verse citations (Murugan 39/39, Devi 11/11, 0 warnings). Five Murugan briefs now follow the text (sea/mango tree, the two halves as cock and peacock with Indra's earlier peacock mount, Veerabahu frees Jayanta, wedding at Thiruparankundram); the 'sea dried by the Vel' is the songs' telling, not the Puranam's. Kanchi Puranam (Sivagnana Munivar, vv. 1-1691) searched: invocation vv. 4-6 support the Ekambam legend; no 'thirty-two dharmas'. Then the Valli wooing (Daksha Kandam padalam 24), Krouncha (Asura Kandam 1210-1222) and Agastya (no verse found) were checked: Murugan 60/60. Nothing is open for the Kanda Puranam itself.

**Audit of all 142 stories (2026-11-10/11): see `AUDIT.md`** (generated by `scripts/audit_all.py`). Two levels: (1) every quote, title, count, URL, verse number and opening word exists and matches; (2) a content review: cited passages were read against what each story claims. It found and fixed: a wrong Valmiki sarga (yajna, Bala 31 -> 30), unread or non-supporting Shiva Puranic refs, 7 empty and ~13 duplicate or placeholder Vishnu briefs, and several wrong details in the newer briefs (Yazhpanar's yazh, the hunchback, Brahma's imprisonment, Krouncha, Rudrasarman). 104 build-time checks now tie the newer sets' specifics to verses. Nothing is left claimed that a text I opened contradicts; what rests only on songs or tradition is labelled so. The Vishnu and Shiva reading PDFs were not rebuilt.

**New story sets, read and source-checked (2026-11-10).** Six folders built by `scripts/build_new_sets.py`: `sambandar/` (12 stories, 108 songs), `saints/` (10, 24), `devi/` (12, 40), `murugan/` (12, 381), `ganesha/` (3, 9), `tamil-lore/` (5, 21). Every story was read and corrected, apart from the big Murugan lists where the doubtful songs were read (see each file's 'Hand-read notes'). 66 citations are machine-checked on every build against cached texts in `scripts/.cache/` (git-ignored): Periya Puranam sections from thevaaram.org (28 Sambandar, 18 Sundarar/Cheraman/Kannappar/Kochchengat), Tiruvilaiyadal Puranam padalams and the Kanda Puranam first kandam from Tamil Wikisource. To rebuild the caches on another machine: download `onepage.php?thiru=12&Song_idField=12000+10n` (n = 0-70), the Wikisource pages, and re-parse (see the script header). Results worth knowing: the Thiruvanaikka spider story is in the Periya Puranam itself (Kochchengat Chola puranam); Sundarar and the crocodile is not in the Puranam; the Kamakshi thirty-two dharmas have no findable source; songs 555, 862, 911 mean 'father' (Shiva), not Appar; Yuddha Kandam and the later Kanda Puranam kandams are not on Wikisource, so the Surasamharam, Valli and Deivayanai stories rest on the songs' commentary only. No PDFs (owner decision). Not done: the Devi Mahatmya Sanskrit text (could not be fetched), Tevaram hymn numbers for Sundarar, Tiruvasagam, Tirumurugatruppadai. Committed on `next`.

**Shiva: first full pass done (2026-10-26).** 379 shortlisted songs hand-read, plus 6 from a second pass; 309 have a Shiva reading, 238 with a story in 20 stories, 71 without; 76 shortlisted songs were not about Shiva. Verse references from three research passes (Sanskrit, Tamil deeds, saints/Murugan); master build and reading PDF (`thiruppugazh-shiva-stories.pdf`, 572 pages). 12 stories have a Sanskrit reference, 19 a confirmed Tamil Shaiva verse, 11 both, none has neither. Open: gaps listed in `shiva/SOURCES.md` (Yama, Dakshinamurti, Bhikshatana, Pranava-at-Swamimalai, Sarabha), owner review of the PDF and of the 89 low-confidence songs, Tirumurai 9/11/12 and Tirukkovaiyar not searched. Nothing is committed.

Last updated: 2026-10-26 (session 1, second part)

## Done

- Created `scriptures/` with README, this file, the shortlist script and generated output.
- Shortlist of 272 songs that call Murugan a nephew (மருகோனே, மருகா, மருக, மருகன், மருமகன்).
  See `vishnu/shortlist.md`.
- First-pass keyword tags: Vishnu name seen (146 songs) and story hints (114 songs have at
  least one). These are guesses.

- Read all 272 songs' lines and mapped each to one or more stories (`vishnu/song-story-map.txt`), 68 story slugs.
- Wrote a brief and source pointers per story (`scripts/story_data.py`) and generated `stories/`, `STORIES.md`, `by-song.md`.
- Source pointers are **story-level** (sarga / padalam / chapter / pasuram), not verse-level. Marks: ✔ checked online
  this session, ? from memory. See `vishnu/SOURCES.md`.

- Verse-level pass for the Ramayana: 94 songs assigned to 31 episodes with Valmiki sarga.shloka and Kamba
  padalam+verse (`vishnu/ramayana-verses.md`, `vishnu/ramayana-episodes.md`). Kamba numbers are per padalam
  (Tamil Wikisource). Three Rama songs (156, 237, 449) have no specific episode.

- Verse-level pass for Krishna and the Mahabharata: 69 songs, 31 episodes, Bhagavata verse ranges and Critical
  Edition Mahabharata lines (`vishnu/krishna-verses.md`, `vishnu/krishna-episodes.md`). Every cited number is checked by
  the build script.

- Parallel pass (6 agents): avatars verse-level (78 songs, 12 episodes), Divya Prabandham for Ramayana, Krishna and
  avatars (`dp-*.md`, `dp/*.json`), remaining Kamba verses pinned, and a re-read of the vague songs (corrections applied to
  `song-story-map.txt`, two new stories `ram-sita-abduction` and `ram-sita-jewels`).

- Master build (`scripts/build_master.py`): all sources joined per story; reading PDF written to
  `scriptures/thiruppugazh-vishnu-stories.pdf` (188 pages). Map corrections from the general-songs review are applied.
  Final counts: 68 stories with songs (65 real + 3 placeholders), 228 songs with a story, 44 without.

## Next (in order, replaces the earlier list)

00000. Read the PDF and mark corrections; then re-run `build_master.py`. Remaining open items are listed below.

0000. Spot-check the Divya Prabandham Tamil first-words and a sample of verse numbers against a printed edition;
      merge the `dp/*.json` into per-story files; write the Harivamsa/Narakasura pass; pin the last Kamba scenes;
      read the remaining 34 songs that stay `vishnu-general`; decide whether to add running Kamban Kazhagam numbers.

000. Verse-level pass for the avatar songs (Gajendra, Vamana, Narasimha, churning, Varaha, Matsya, Kurma) with
     Bhagavata verses; then the Divya Prabandham for every story. The 38 `vishnu-general` songs still need a reading.

00. Pin the remaining Kamba verses listed in SOURCES.md; decide whether to add Kamban Kazhagam running numbers.
    Then repeat the verse-level pass for Krishna songs (Bhagavata verses), avatars, Mahabharata, and the
    Divya Prabandham.

0. **Verse level.** For each song, narrow the story-level pointer to the specific sarga/verses the line alludes to
   (start with Ramayana, 71 songs on the Ravana war), choose a Kamba edition and add verse numbers, check every `?`,
   and find Divya Prabandham verses (only Gajendra and four Tiruppavai verses are confirmed).
   Also re-read the ~38 `vishnu-general` songs and the `low` confidence rows in the map.

## Earlier list (still valid for the shortlist review)

1. **Owner review of the shortlist.** Skim `vishnu/shortlist.md`, especially the 126 songs
   under "No Vishnu name found". Note any that are not about Vishnu.
2. **Settle the story list.** Likely candidates from the hints: Ramayana (35 songs),
   Krishna / Bhagavatam (17), temple Vishnu such as Srirangam / Tirupati (16), Gajendra moksha
   (14), Adi Sesha / reclining (10), Mahabharata (10), Samudra manthana (6), Narasimha (4),
   Vamana-Bali (2), Matsya (3), Varaha (1). Decide the order to write them.
3. **Improve the tagging** before writing stories: add epithets from songs read so far to
   `VISHNU_NAMES` / `STORIES` in `scripts/shortlist_maruga.py`, rerun, and shrink the
   158 untagged songs.
4. **Write the first story file** in `vishnu/stories/` (suggest starting with the Ramayana
   songs, the largest group), then agree the template with the owner before doing the rest.

## Later / ideas (not started)

- Widen the net beyond the nephew word: songs naming Vishnu or his avatars without
  மருகன் (search for `மால்`, `அரி`, `ராமன்`, `கண்ணன்`, `நாரணன்`, ...).
- Other deities and themes in their own folders (Shiva, Brahma, Devi, Skanda Purana lore).
- Whether any of this ever goes into the app is undecided; the app is offline and the
  product principles in CLAUDE.md apply. No app change is planned.

## Notes

- Nothing under `scriptures/` has been committed. Commit only when the owner asks.
- Data source: `assets/thiruppugazh.db`, column `songs.lyrics_list` (1340 songs).
- The Tamil lyrics are in sandhi form; the `mayuragiri_lyrics_separated` column has
  word-separated Tamil for many songs and could help later reading (it covers about 1300 of the 1340 songs).
