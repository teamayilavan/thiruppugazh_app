"""Photographs every feature: python tour.py ta|en light|dark [step ...]   -> screens/<lang>-<theme>/"""
from phone import *

lang, theme, steps = sys.argv[1], sys.argv[2], sys.argv[3:]
T = json.loads((REPO / f"lib/l10n/app_{lang}.arb").read_text("utf-8"))
L = lambda key: re.escape(T[key])
# Muthaitharu has no English text, so English uses another well-loved song.
SONG = 6 if lang == "ta" else 228
S = lambda name: shot(f"{lang}-{theme}/{name}")


def tab(key):
    tap("^" + L(key) + r"\n")


def song(n, wait=3):
    launch(f"thiruppugazh://song/{n}", wait)


def seek(pattern, y=1500, tries=14):
    """Scroll until the text is on screen and near y."""
    for _ in range(tries):
        hits = [n for n in nodes() if n[0] and re.search(pattern, n[0]) and n[3][1] > 250]
        if hits:
            d = hits[0][3][1] - y
            if abs(d) > 120:
                sh(f"input swipe 540 {1300 + min(max(d, -900), 900) // 2} 540 {1300 - min(max(d, -900), 900) // 2} 900")
                time.sleep(1)
            return
        swipe(1900, 700, 500)
    raise SystemExit("cannot find " + pattern)


def quiz(n):
    """Keeps the pictures of questions answered rightly: q<k>-ask, -pick, -right; then the result."""
    row = sqlite3.connect(REPO / "assets/thiruppugazh.db").execute("SELECT * FROM songs WHERE id = ?", (n,))
    cols = [c[0] for c in row.description]
    data = dict(zip(cols, row.fetchone()))
    lines = [x.strip() for x in json.loads(data["lyrics_list"])]
    get = lambda key: json.loads(data[key] or "[]")
    words, means = get("words"), get("meanings")       # the quiz is in Tamil whatever the app's language
    split = [x.strip() for x in get("mayuragiri_lyrics_separated")] + lines
    song(n)
    tap("^" + L("play") + "$")
    time.sleep(1.5)
    for k in range(5):
        if any(re.search("^" + L("playAgain"), x[0]) for x in nodes()):
            break
        S(f"quiz/{n}-{k}-ask")
        ns = nodes()
        check = [x for x in ns if x[0] == T["playCheck"]]
        opts = [x for x in ns if x[0] and 700 < x[2] < 2050 and x[3][2] - x[3][0] > 250 and x[0] != T["playCheck"]]
        order = any(T["playOrderLines"] in x[0] for x in ns)
        if order:  # the lines move as they are chosen: tap the earliest one still below the slots
            for _ in range(sum(any(x[0] == str(i) for x in ns) for i in range(1, 7))):
                left = sorted((lines.index(x[0].strip()), x) for x in nodes() if x[0].strip() in lines)
                left = [x for _, x in left if x[1] < 620 and x[3][0] < 80]
                if left:
                    sh(f"input tap {left[0][1]} {left[0][2]}")
                    time.sleep(0.5)
        else:
            if any(T["playNextLine"] in x[0] for x in ns):
                want = [x for x in opts if x[0].strip() in lines]
            elif any(T["playMeaning"] in x[0] for x in ns):
                want = [x for x in opts if any(w.strip(" :") in y[0] and x[0].strip()[:25] in m for y in ns for w, m in zip(words, means))]
            else:
                want = [x for x in opts if any(y[0].replace(T["playBlank"], x[0]).split() == ln.split() for y in ns for ln in split)]
            o = (want or opts)[0]
            sh(f"input tap {o[1]} {o[2]}")
            time.sleep(0.4)
        time.sleep(0.5)
        S(f"quiz/{n}-{k}-pick")
        if not check:
            print([x[0] for x in ns if x[0]])
        sh(f"input tap {check[0][1]} {check[0][2]}" if check else "input tap 540 2230")
        time.sleep(1.5)
        ok = any(x[0].strip() == T["playCorrect"] for x in nodes())
        S(f"quiz/{n}-{k}-{'right' if ok else 'wrong'}")
        tap("^" + L("playNext") + "$", 1.0)
    time.sleep(1)
    S(f"quiz/{n}-result")


def home():
    sh(f"am force-stop {PKG}"); launch(wait=8); S("home"); swipe(1900, 900); S("home-list")


def learn():
    sh(f"am force-stop {PKG}"); launch(wait=7); tab("learn"); S("learn")
    tap("^" + L("learnPath") + r"\n"); time.sleep(1); S("path"); swipe(1900, 900); S("path2")
    back(); tap("^" + L("learnMySongs") + r"\n"); S("mysongs"); back()
    tap("^" + L("prayers") + r"\n"); time.sleep(1); S("prayers"); back()


def practise():
    sh(f"am force-stop {PKG}"); launch(wait=7); tab("learn")
    tap("^" + L("learnStart") + "$"); time.sleep(1); S("practise1")
    tap("^" + L("learnHint") + "$"); S("practise2"); tap("^" + L("learnShow") + "$"); S("practise3")


def reading():
    song(SONG); S("song"); seek("^" + L("listen") + "$", 700); S("words")
    tap("^" + L("listen") + "$", 2.5); S("listen0"); tap("^" + L("chantPlay") + "$", 6); S("listen"); tap("^" + L("chantPause") + "$"); back()
    seek("^" + L("meaning") + "$" if "meaning" in T else ".", 500); S("meaning")


def chant():
    song(SONG); tap("^" + L("chantingMode") + "$", 2); S("chant"); tap("^" + L("chantNext") + "$"); S("chant2")
    tap("^" + L("chantAuto") + "$"); tap("^" + L("chantPlay") + "$", 5) if where_opt("^" + L("chantPlay") + "$") else None
    S("chant-auto")


def prayer():
    """A gentle one, chosen from the list."""
    sh(f"am force-stop {PKG}"); launch(wait=7); tab("learn"); tap("^" + L("prayers") + r"\n"); time.sleep(1)
    sh("input tap 1010 145"); time.sleep(1.5); tap("^உம்பர் தரு"); time.sleep(1); S("prayers")
    if any(x[0] == T["meaning"] for x in nodes()):
        tap("^" + L("meaning") + "$"); S("prayer-meaning")


def spell():
    """The same song, spelt four ways."""
    sh(f"am force-stop {PKG}"); launch(wait=7); tab("songs"); tap("^" + L("globalSearch") + "$", 1.5)
    for i, w in enumerate(["muthaitharu", "muththaitharu", "muttaittaru", "muthai tharu"]):
        sh("input keyevent --longpress " + " ".join(["67"] * 16)); sh("input text '" + w.replace(" ", "%s") + "'"); time.sleep(2.5); S(f"spell{i}")


def begins(key):
    return "^" + L(key)


def keep():
    """The heart, the category list and a category."""
    clean_bar(); song(SONG)
    if where_opt(begins("removeFromFavorites")):
        tap(begins("removeFromFavorites"), 6)
    S("fav0"); tap(begins("addToFavorites"), 0.8); S("fav1"); time.sleep(5)
    tap(begins("addToCategories"), 1.5); S("cat-sheet0")
    tap("^" + ("குழந்தைகளுக்கு" if lang == "ta" else "For the children"), 1.2); S("cat-sheet1"); tap(begins("save") + "$", 2)
    sh(f"am force-stop {PKG}"); launch(wait=7); tab("categories"); S("categories"); tap("^" + ("குழந்தைகளுக்கு" if lang == "ta" else "For the children"), 1.5); S("cat-songs")


def mark():
    """Highlighting a line, the note and the links of a song."""
    clean_bar(); song(SONG)
    first = json.loads(sqlite3.connect(REPO / "assets/thiruppugazh.db").execute(
        f"SELECT {'lyrics_list' if lang == 'ta' else 'english_lyrics_list'} FROM songs WHERE id = ?", (SONG,)).fetchone()[0])[0]
    top = where("^" + re.escape(first.strip()[:12]), last=True)[3][1]
    S("mark0"); sh(f"input swipe 250 {top + 95} 250 {top + 95} 900"); time.sleep(1); S("mark1")
    sh(f"input tap 370 {top - 62}"); time.sleep(1.2); S("mark2"); time.sleep(4)
    tap(begins("songNote"), 1.5); S("note")


def tools():
    """The end of the song page: links and search."""
    clean_bar(); song(SONG)
    for _ in range(14):
        swipe(2000, 400, 200, 0.3)
    time.sleep(1); S("tools"); tap(begins("searchOnYouTube"), 1.5); S("tools-youtube"); back()
    tap(begins("addLink"), 1.5); S("tools-link"); back()


def library():
    clean_bar(); sh(f"am force-stop {PKG}"); launch(wait=7); tab("myLibrary"); time.sleep(1); S("lib-highlights")
    tap(begins("notes")); S("lib-notes"); tap(begins("links")); S("lib-links")


def homes():
    """Recent songs, a random one, and a temple."""
    for n in (228, 78, 3, 21, 13, SONG):
        song(n, 2)
    clean_bar(); sh(f"am force-stop {PKG}"); launch(wait=7); tab("songs"); swipe(1900, 900); S("home-list")
    tap(begins("homeRecent"), 1.5); S("recent"); back()
    tap(begins("randomSong"), 2.5); S("random"); back()
    tap(begins("temples"), 2); S("temples"); sh("input tap 300 420"); time.sleep(2); S("temple-songs")


def where_opt(p):
    return any(re.search(p, n[0]) for n in nodes() if n[0])


def temples():
    sh(f"am force-stop {PKG}"); launch(wait=7); tab("songs"); swipe(1900, 1300); tap("^" + L("temples") + "$", 2); S("temples")


def lists():
    sh(f"am force-stop {PKG}"); launch(wait=7)
    tab("categories"); S("categories"); tab("myLibrary"); time.sleep(1); S("library"); tab("more"); S("more")


def backup():
    sh(f"am force-stop {PKG}"); launch(wait=7); tab("more"); time.sleep(1); seek("^" + L("exportData"), 900); S("backup")


def search():
    sh("ime enable com.google.android.inputmethod.latin/com.android.inputmethod.latin.LatinIME"); sh(f"am force-stop {PKG}"); launch(wait=7); tab("songs"); tap("^" + L("globalSearch") + "$", 1.5)
    sh("input text muthaitharu"); time.sleep(2.5); S("search"); back(); S("search2")


if __name__ == "__main__":
    if "noseed" not in steps:
        seed(lang, theme)
        launch(wait=12)
    for s in [x for x in steps if x != "noseed"] or ["home", "learn", "temples", "lists", "search", "reading", "chant", "practise"]:
        try:
            quiz(int(s[4:])) if s.startswith("quiz") else globals()[s]()
        except (SystemExit, KeyError) as e:
            print("FAILED", s, e)
