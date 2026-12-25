"""Drives the demo copy of the app (org.ayilavan.thiruppugazh.check) on the emulator.

The demo copy is a release build with applicationIdSuffix ".check", so the real app's data is never
touched. seed() replaces only the demo copy's data, with invented favourites and progress.
"""
import json
import os
import re
import sqlite3
import subprocess
import sys
import tempfile
import time
import xml.etree.ElementTree as ET
from datetime import date, datetime, timedelta
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8")
ADB = os.path.join(os.environ["LOCALAPPDATA"], "Android", "Sdk", "platform-tools", "adb.exe")
PKG = "org.ayilavan.thiruppugazh.check"
DATA = f"/data/data/{PKG}"
HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]


def adb(*args, check=True):
    return subprocess.run([ADB, *args], capture_output=True, check=check).stdout


def sh(cmd):
    return adb("shell", cmd, check=False).decode("utf-8", "replace")


# ---- sample data ----------------------------------------------------------
def fingerprint(lines):
    """lib/utils/verse_fingerprint.dart"""
    h = 0x811C9DC5
    for b in "".join(c for c in "".join(lines) if 0x0B80 <= ord(c) <= 0x0BFF).encode():
        h ^= b
        h = (h * 0x193 + ((h & 0xFF) << 24)) & 0xFFFFFFFF
    return f"f1:{h:08x}"


def verses(lines, size):
    """lib/utils/verses.dart"""
    size, out, cur = size or 2, [], []
    for i, line in enumerate(lines):
        if line.strip():
            cur.append(line.strip())
        if (i + 1) % size == 0 and cur:
            out.append(cur)
            cur = []
    return out + ([cur] if cur else [])


def seed(lang="ta", theme="light"):
    adb("root", check=False)
    adb("wait-for-device")
    sh(f"am force-stop {PKG}")
    owner = sh(f"stat -c %u {DATA}").strip()
    path = json.loads((REPO / "assets/learning_path.json").read_text("utf-8"))["levels"]
    now, today = datetime.now(), date.today()
    with tempfile.TemporaryDirectory() as tmp:
        local = os.path.join(tmp, "demo.db")
        with open(local, "wb") as f:
            f.write(adb("exec-out", "cat", f"{DATA}/databases/thiruppugazh.db"))
        db = sqlite3.connect(local)
        for t in ("verse_progress", "song_recitations", "learning_songs", "highlights", "notes", "links", "song_categories"):
            db.execute(f"DELETE FROM {t}")
        db.execute("DELETE FROM categories WHERE id > 1")
        db.execute("UPDATE songs SET is_favorite = 0")
        fav = [6, 21, 7, 13, 1307]
        for s in fav:
            db.execute("UPDATE songs SET is_favorite = 1 WHERE id = ?", (s,))
        names = {"ta": ["காலைப் பாராயணம்", "குழந்தைகளுக்கு", "சஷ்டி விரதம்"], "en": ["Morning prayer", "For the children", "Sashti"]}[lang]
        for name, ids in zip(names, ([21, 7, 6], [3, 329, 399, 13], [31, 78])):
            cid = db.execute("INSERT INTO categories(name) VALUES (?)", (name,)).lastrowid
            db.executemany("INSERT INTO song_categories VALUES (?, ?)", [(i, cid) for i in ids])

        def learn(song, days_ago, box, started=99, due=5, recited=False):
            lyr, tune = db.execute("SELECT lyrics_list, tune_list FROM songs WHERE id = ?", (song,)).fetchone()
            vs = verses(json.loads(lyr), len(json.loads(tune or "[]")))
            at = (now - timedelta(days=days_ago)).isoformat()
            db.execute("INSERT INTO learning_songs(song_id, added_at) VALUES (?, ?)", (song, at))
            for i, v in enumerate(vs[:started]):
                db.execute("INSERT INTO verse_progress VALUES (?,?,?,?,?,?,?,?,0)",
                           (song, i, fingerprint(v), box, (today + timedelta(days=due)).isoformat(), at, at, box))
            if recited:
                db.execute("INSERT INTO song_recitations VALUES (?,?,?,?,?,3,0)",
                           (song, 5, (today + timedelta(days=20)).isoformat(), (today - timedelta(days=2)).isoformat(), at))
            return len(vs)

        for n, s in enumerate(path[0]["songs"] + path[1]["songs"]):
            learn(s, 60 - n, 6, due=20, recited=True)
        for n, s in enumerate(path[2]["songs"][:5]):
            learn(s, 30 - n, 6, due=15, recited=True)
        learn(path[2]["songs"][5], 6, 3, due=2)
        learn(path[2]["songs"][6], 2, 2, started=2, due=0)
        first = json.loads(db.execute("SELECT lyrics_list FROM songs WHERE id = 6").fetchone()[0])[0]
        db.execute("INSERT INTO highlights(song_id, verse_index, text_content, created_at) VALUES (6, 0, ?, ?)", (first, now.isoformat()))
        db.execute("INSERT INTO highlights(song_id, verse_index, text_content, created_at) VALUES (228, 0, ?, ?)", ("pAdhi madhi nadhi pOdhum aNisadai", now.isoformat()))
        note = {"ta": "காலையில் பாடவும். பொருளை மீண்டும் படிக்க.", "en": "Sing in the morning. Read the meaning again."}[lang]
        db.execute("INSERT INTO notes(song_id, content, created_at, updated_at) VALUES (?, ?, ?, ?)", (6 if lang == "ta" else 228, note, now.isoformat(), now.isoformat()))
        more = {"ta": ["குழந்தைகளுக்குச் சொல்லித் தரவும்.", "சஷ்டி நாளில் பாட."], "en": ["Teach this one to the children.", "For Sashti day."]}[lang]
        for s, text in zip((21, 7), more):
            db.execute("INSERT INTO notes(song_id, content, created_at, updated_at) VALUES (?, ?, ?, ?)", (s, text, now.isoformat(), now.isoformat()))
        for s in (21, 13):
            line = json.loads(db.execute("SELECT lyrics_list FROM songs WHERE id = ?", (s,)).fetchone()[0])[0]
            db.execute("INSERT INTO highlights(song_id, verse_index, text_content, created_at) VALUES (?, 0, ?, ?)", (s, line, now.isoformat()))
        find, page = {"ta": ("பாடும் காணொளிகள்", "பாடலின் பக்கம்"), "en": ("Videos of this song", "This song's page")}[lang]
        for s, url, name in ((6, "https://www.youtube.com/results?search_query=muthaitharu", find), (228, "https://www.youtube.com/results?search_query=pathi+mathi+nathi", find),
                             (21, "https://kaumaram.com/thiru/nnt0021_u.html", page)):
            db.execute("INSERT INTO links(song_id, url, title, created_at) VALUES (?, ?, ?, ?)", (s, url, name, now.isoformat()))
        db.commit()
        db.close()
        adb("push", local, "/data/local/tmp/demo.db")
        strings = {"app_language": lang, "themeMode": theme, "lyrics_language": lang}
        xml = "".join(f'<string name="flutter.{k}">{v}</string>' for k, v in strings.items())
        prefs = os.path.join(tmp, "p.xml")
        Path(prefs).write_text(f"<?xml version='1.0' encoding='utf-8' standalone='yes' ?>\n<map>{xml}"
                               '<boolean name="flutter.discover_card_dismissed" value="true" />'
                               '<boolean name="flutter.learn_path_following" value="true" /></map>', "utf-8")
        adb("push", prefs, "/data/local/tmp/p.xml")
    d, p = f"{DATA}/databases/thiruppugazh.db", f"{DATA}/shared_prefs/FlutterSharedPreferences.xml"
    sh(f"cat /data/local/tmp/demo.db > {d}; rm -f {d}-journal {d}-wal {d}-shm; cat /data/local/tmp/p.xml > {p}; "
       f"chown {owner}:{owner} {d} {p}; rm /data/local/tmp/demo.db /data/local/tmp/p.xml")
    clean_bar()


def clean_bar():
    sh("settings put global sysui_demo_allowed 1")
    sh("ime disable com.google.android.inputmethod.latin/com.android.inputmethod.latin.LatinIME")  # no floating keyboard bar
    b = "am broadcast -a com.android.systemui.demo -e command"
    for c in ("enter", "clock -e hhmm 0600", "battery -e level 100 -e plugged false",
              "network -e wifi show -e level 4 -e mobile hide", "notifications -e visible false"):
        sh(f"{b} {c}")


# ---- driving ----------------------------------------------------------------
def nodes():
    for _ in range(4):
        sh("uiautomator dump /sdcard/ui.xml")
        raw = adb("exec-out", "cat", "/sdcard/ui.xml", check=False).decode("utf-8", "replace")
        if "<hierarchy" in raw:
            break
    out = []
    for n in ET.fromstring(raw[raw.index("<"):]).iter("node"):
        x1, y1, x2, y2 = map(int, re.findall(r"\d+", n.get("bounds")))
        if n.get("text") == "Wait":  # "System UI isn't responding": the emulator is busy
            sh(f"input tap {(x1 + x2) // 2} {(y1 + y2) // 2}")
            time.sleep(4)
            return nodes()
        out.append((n.get("text") or n.get("content-desc") or "", (x1 + x2) // 2, (y1 + y2) // 2, (x1, y1, x2, y2)))
    return out


def where(pattern, last=False):
    hits = [n for n in nodes() if n[0] and re.search(pattern, n[0])]
    if not hits:
        raise SystemExit(f"not on screen: {pattern}\n" + "\n".join(repr(n[0][:60]) for n in nodes() if n[0]))
    return hits[-1 if last else 0]


def tap(pattern, wait=1.2, last=False):
    _, x, y, _ = where(pattern, last)
    sh(f"input tap {x} {y}")
    time.sleep(wait)
    return x, y


def swipe(y1, y2, ms=500, wait=0.8):
    sh(f"input swipe 540 {y1} 540 {y2} {ms}")
    time.sleep(wait)


def back(wait=1.0):
    sh("input keyevent 4")
    time.sleep(wait)


def launch(link=None, wait=9):
    act = f"-n {PKG}/org.ayilavan.thiruppugazh.MainActivity"
    sh(f"am start -a android.intent.action.VIEW -d {link} -p {PKG}" if link else f"am start {act}")
    time.sleep(wait)


def shot(name):
    f = HERE / "screens" / f"{name}.png"
    f.parent.mkdir(parents=True, exist_ok=True)
    f.write_bytes(adb("exec-out", "screencap", "-p"))
    # Where each card and button is, for cutting them out: [text, x, y, width, height]
    f.with_suffix(".json").write_text(json.dumps(
        [[t, x1, y1, x2 - x1, y2 - y1] for t, _, _, (x1, y1, x2, y2) in nodes() if t], ensure_ascii=False), "utf-8")
    print("shot", name, flush=True)


class Rec:
    """with Rec("name", seconds): taps... ; saved as clips/name.mp4"""

    def __init__(self, name, seconds):
        self.name, self.seconds = name, seconds

    def __enter__(self):
        self.p = subprocess.Popen([ADB, "shell", f"screenrecord --time-limit {self.seconds} --bit-rate 20000000 /sdcard/r.mp4"])
        time.sleep(1)

    def __exit__(self, *_):
        self.p.wait()
        time.sleep(0.6)
        (HERE / "clips").mkdir(exist_ok=True)
        adb("pull", "/sdcard/r.mp4", str(HERE / "clips" / f"{self.name}.mp4"))
        print("clip", self.name)
