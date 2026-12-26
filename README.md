# Thiruppugazh (திருப்புகழ்)

<div align="center">
  <img src="assets/images/hero.png" alt="Thiruppugazh Banner" width="100%" height="auto" />
  
  <br/>
  
  [![Get it on Google Play](https://play.google.com/intl/en_us/badges/static/images/badges/en_badge_web_generic.png)](https://play.google.com/store/apps/details?id=org.ayilavan.thiruppugazh)

  <br/>

  [![CI](https://github.com/teamayilavan/thiruppugazh_app/actions/workflows/ci.yml/badge.svg)](https://github.com/teamayilavan/thiruppugazh_app/actions/workflows/ci.yml)
  [![License: AGPL v3](https://img.shields.io/badge/License-AGPL%20v3-blue.svg)](LICENSE)
</div>

An offline companion for reading, chanting and remembering the Thiruppugazh of Arunagirinathar.
In Tamil and English, free, with no ads, no accounts and no tracking.

**On Google Play:** version 1.9.0. **Next:** version 2.0.0, ready on the `next` branch, with learning by heart and daily prayers
([see below](#-coming-in-version-2)).

### 📚 Read and find
-   **Song Library**: 1,340 songs with *Padal* (lyrics), *Porul* (meaning), *Santham* (tune pattern) and *Thiruthalam* (temple).
-   **Word-by-word Meanings**: Meanings beside the word-separated lyrics (*Padham*), so each line can be read the way it is meant to be understood.
-   **Smart Search**: By song number, title, opening words, lyrics, temple or tune. It forgives spelling: type `muthaitharu` in English letters, mix up ன/ந or ல/ள/ழ in Tamil, or put the words in any order.
-   **Temples**: Browse songs by temple, with the six *Arupadai Veedu* abodes at the top.
-   **Today's Song, Random Song and Recent**: A song for the day (also as a home-screen widget), a surprise when you want one, and the songs you opened last.

### 🕉️ Chant and keep
-   **Chanting Mode**: One verse at a time in large text, with the tune as a cue and the screen kept awake. Move by hand, or let it advance at a pace you choose. Carry on later from the verse where you stopped.
-   **Favorites & Categories**: Keep the songs you love at hand and arrange the rest into your own lists.
-   **Highlights, Notes & Links**: Highlight verses, write notes, and attach web links (a recital, a discourse) to any song. Links can be shared straight to the app from YouTube or a browser.
-   **Share**: Send a song's text, or a link that opens it in the app.
-   **Daily Reminder**: An opt-in notification at a time you choose, entirely offline.
-   **Comfortable to read**: Adjustable lyrics size, light and dark modes, and a two-pane layout on tablets.

### 🌱 Coming in version 2
Version 2.0.0, on the `next` branch. Not on Google Play yet.
-   **Learn by Heart**: Learn a song a verse at a time, then revise it at growing intervals. Practise any song as often as you like, and recite the whole song once its verses are steady.
-   **Learning Path**: 110 short songs in 14 levels, at your own pace.
-   **Daily Prayer**: A prayer from the songs each day, and a feed of 425 prayers with their meanings, to keep or share.
-   **Listen** (Android): The word-separated lyrics read aloud, slowly, in a female or male computer voice, with each word marked, in Tamil or English letters. Works offline.
-   **Quiz**: A few questions from a song, or a quick round from the songs you know.
-   **Practice Reminder**: Opt-in, and only when something is due.
-   **Pictures of Murugan**: Six on the home screen, a different one each time you open the app.
-   **The Peacock**: A young devotee peacock keeps you company in quiet moments, and can be hidden.

No points, streaks or leaderboards. The full list is in the [changelog](CHANGELOG.md).

### 🛡️ Privacy
-   **No tracking, no ads, no accounts.** The app works entirely offline.
-   **Your data stays yours**: Favorites, categories, notes, highlights and links are backed up to your own Google account by Android's Auto Backup, with no server of ours involved. You can also export and import them yourself. Version 2 adds your learning progress and favorite prayers.
-   **Safe updates**: Every update is tested against the databases of earlier versions so that nothing you saved is lost.

### 🔓 Open Source
We built this application as completely **Open Source**, allowing anyone to verify the code, contribute, and improve the app for everyone. Licensed under the [GNU Affero General Public License v3.0](LICENSE) — you're free to use, study, modify, and redistribute this code, provided derivative works (including ones you run as a network service) stay open under the same license.


### 🌏 Tamil and English
The app language and the lyrics language are chosen separately. Romanised lyrics and titles are available for all but a few songs, which are shown in Tamil.

## 👨‍💻 For Developers

We welcome contributions! Whether you want to fix a bug, add a feature, or improve documentation.

### Documentation
-   [**Contributing Guide**](CONTRIBUTING.md): How to propose changes, coding conventions and the PR process.
-   [**Setup Guide**](docs/setup.md): How to build and run the app.
-   [**Architecture**](docs/architecture.md): Screens, navigation and state.
-   [**Database**](docs/database.md): The SQLite schema, migrations and known data issues.
-   [**Backup**](docs/automated-backup-plan.md): How Auto Backup and manual export/import fit together.
-   [**Web App**](docs/web-app.md): The static fallback site for shared song links.
-   [**Working Agreements**](CLAUDE.md): How changes are made (confirm first, protect user data, test upgrades).
-   [**Listen**](docs/listen.md): The split lyrics read aloud, offline.
-   [**Roadmap**](docs/roadmap.md) and [**Changelog**](CHANGELOG.md): What is coming, and what has changed.

`main` always matches the version on Google Play. New work goes to `next` first.

### Tech Stack
-   **Framework**: Flutter & Dart (Android)
-   **Database**: SQLite (`sqflite`)
-   **State Management**: Provider
-   **Design**: Material 3, with the app's own green palette ([color guide](docs/color-guide.md))


## 🙏 Credits
**Thirumuruga Peruman** and **Arunagirinathar**

-   Senthil Aandavan Adimai **Uma Maheswari**, Thiruppugazh Adimai **Lakshmi Narasiman**, Arunagirichelvar **Magendran Balakisten**
-   **Sri Gopala Sundaram**: author of the explanatory text
-   **Thiru. Sendhan** and the **Kaumaram.com team**: for making the Thiruppugazh available online
-   **Mayuragiri.com team**: word-separated lyrics
-   **Muruga devotees worldwide**: for their devotion, prayers and support

## ⚠️ Disclaimer

This application is provided "as is" without warranty of any kind. While we strive for accuracy in the content (lyrics, meanings), errors may exist. Users are encouraged to cross-reference with authoritative texts. 

## 📄 License

Copyright (C) 2026 Team Ayilavan.

Licensed under the [GNU Affero General Public License v3.0](LICENSE) (AGPL-3.0-or-later). You're free to use, study, modify, and redistribute this code under the same terms — including if you run a modified version as a network service, per AGPL's core requirement (see the LICENSE file, section 13).

---

<div align="center">
<h3>Muruga Saranam 🙏</h3>
</div>


---

<div align="center">
  Made with ❤️ and devotion by Team Ayilavan
</div>
