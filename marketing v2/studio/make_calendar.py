"""The posting calendar and the folder to copy to Google Drive.

python make_calendar.py 2027-01-05      the day v2 is live on Google Play

Writes ../posting-calendar.xlsx (type another day in it and every date moves), ../posting-calendar.pdf, and
../Thiruppugazh v2 marketing/ (one numbered folder per post, then all pictures). Captions come from ../share-copy.md.
"""
import base64
import html
import io
import re
import shutil
import sys
import zipfile
from datetime import date, timedelta
from pathlib import Path

from openpyxl import Workbook
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.worksheet.datavalidation import DataValidation
from PIL import Image
from playwright.sync_api import sync_playwright

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
DRIVE = ROOT / "Thiruppugazh v2 marketing"
LINK = "https://play.google.com/store/apps/details?id=org.ayilavan.thiruppugazh"
POOSAM = date(2027, 1, 22)

# (day, kind, name, language, title, status picture)   day: "launch", days after the first Thursday, or a date
POSTS = [
    ("launch", "reel", "app", "ta", "The app video", "01-brand"),
    (0, "reel", "listen", "ta", "Listen", "04-listen"),
    (2, "reel", "app", "en", "The app video", "01-brand"),
    (3, "poster", "05-words", "ta", "Word by word meaning", "05-words"),
    (5, "reel", "quiz", "ta", "Quiz", "03-quiz"),
    (7, "reel", "learn", "ta", "Learn by heart", "02-path"),
    (9, "reel", "listen", "en", "Listen", "04-listen"),
    (10, "poster", "11-daily", "ta", "A song every day", "11-daily"),
    (12, "reel", "home", "ta", "Home page and temples", "09-temples"),
    (14, "reel", "tools", "ta", "Everything on the song page", "06-practise"),
    (POOSAM, "poster", "07-chant", "ta", "Thai Poosam: chanting", "07-chant"),
    (16, "reel", "quiz", "en", "Quiz", "03-quiz"),
    (17, "poster", "10-prayers", "ta", "A prayer for today", "10-prayers"),
    (19, "reel", "search", "ta", "Search", "08-search"),
    (21, "reel", "marks", "ta", "Highlights, notes and links", "12-notes"),
    (23, "reel", "learn", "en", "Learn by heart", "02-path"),
    (24, "poster", "06-practise", "ta", "Practise with hints", "06-practise"),
    (26, "reel", "lists", "ta", "Favorites and categories", "13-lists"),
    (28, "poster", "16-promise", "ta", "No ads, no account", "16-promise"),
    (30, "reel", "home", "en", "Home page and temples", "09-temples"),
    (31, "poster", "15-backup", "ta", "New phone? Take it all along", "15-backup"),
    (33, "poster", "14-language", "ta", "Tamil and English", "14-language"),
    (35, "reel", "tools", "en", "Everything on the song page", "06-practise"),
    (37, "reel", "search", "en", "Search", "08-search"),
    (38, "poster", "09-temples", "ta", "214 temples", "09-temples"),
    (40, "reel", "marks", "en", "Highlights, notes and links", "12-notes"),
    (42, "reel", "lists", "en", "Favorites and categories", "13-lists"),
]
TIMES = {1: "7:30 PM", 3: "7:30 PM", 5: "8:30 PM", 6: "10:00 AM"}      # Tuesday, Thursday, Saturday, Sunday
LANG = {"ta": "Tamil", "en": "English"}


def captions():
    """share-copy.md: {name: (Tamil, English)}, and the music credit."""
    out, credit = {}, None
    for part in re.split(r"^## ", (ROOT / "share-copy.md").read_text("utf-8"), flags=re.M):
        blocks = [re.sub(r"^> ?", "", b, flags=re.M).strip() for b in re.findall(r"(?:^>.*\n?)+", part, flags=re.M)]
        key = re.search(r"\(`([\w-]+?)(?:-\*)?`\)", part.split("\n")[0])
        if key:
            out[key[1]] = blocks[:2]
        elif len(blocks) == 2:
            credit = blocks
    return out, credit


def build(release):
    text, credit = captions()
    first = release + timedelta(days=(3 - release.weekday() - 1) % 7 + 1)      # the first Thursday after it
    rows = []
    for n, (day, kind, name, lang, title, status) in enumerate(POSTS, 1):
        when = release if day == "launch" else day if isinstance(day, date) else first + timedelta(days=day)
        i = 0 if lang == "ta" else 1
        cap = text["poosam" if day == POOSAM else name][i]
        if "#" not in cap:
            cap += "\n\n" + ("#திருப்புகழ் #முருகன் #Thiruppugazh #Murugan" if lang == "ta" else "#Thiruppugazh #Murugan #Tamil")
        extra = (credit[i] + "\n" if kind == "reel" else "")
        cap = cap.replace("\n#", f"\n\n{extra}Google Play: {LINK}\n\n#", 1).replace("\n\n\n", "\n\n")
        files = [ROOT / f"videos/{name}-{lang}.mp4", ROOT / f"videos/{name}-{lang}.jpg"] if kind == "reel" else [ROOT / f"posters/{name}-{lang}.png"]
        if name == "app":
            files.append(ROOT / f"videos/app-{lang}-wide.mp4")
        where = "Instagram, Facebook and YouTube Shorts" if kind == "reel" else "Instagram and Facebook"
        if name == "app":
            where += "; the wide one as a normal YouTube video"
        rows.append(dict(n=n, day=day, when=when, time="7:00 AM" if day == POOSAM else "7:30 PM" if day == "launch" else TIMES[when.weekday()],
                         kind="Video" if kind == "reel" else "Poster", lang=LANG[lang], title=title, caption=cap, files=files, where=where,
                         status=ROOT / f"status/{status}-{lang}.png", folder=f"{n:02d} {title.replace(':', ' -').replace('?', '')} ({LANG[lang]})"))
    # Thai Poosam keeps its date and its number, even when the release day moves the others past it.
    return rows


def sheet(rows, release):
    wb = Workbook()
    ws = wb.active
    ws.title = "Calendar"
    font = lambda **k: Font(name="Arial", size=k.pop("size", 10), **k)
    ws["A1"], ws["A2"] = "Thiruppugazh v2: posting calendar", "The day v2 is live on Google Play:"
    ws["A1"].font, ws["A2"].font = font(size=16, bold=True, color="177A34"), font(bold=True)
    ws["D2"] = release
    ws["D2"].number_format, ws["D2"].font, ws["D2"].fill = "ddd d mmm yyyy", font(bold=True, color="0000FF"), PatternFill("solid", fgColor="FFFF00")
    ws["E2"] = "Change only this yellow cell, and the Posted column. Every date moves by itself, except Thai Poosam. The day here is a suggestion, not a decision."
    ws["A3"] = "Times are IST. Each post has its own folder with the same number. Captions are a draft: please read the Tamil before posting."
    for c in ("E2", "A3"):
        ws[c].font = font(italic=True, color="555555")
    heads = ["No", "Date", "Day", "Time", "What", "Kind", "Language", "Where", "WhatsApp Status, same day", "Caption", "Posted", "Check"]
    line = Side(style="thin", color="D5DDD5")
    for c, h in enumerate(heads, 1):
        x = ws.cell(5, c, h)
        x.font, x.fill = font(bold=True, color="FFFFFF"), PatternFill("solid", fgColor="177A34")
        x.alignment = Alignment(vertical="center", wrap_text=True)
    for i, r in enumerate(rows, 6):
        d = r["day"]
        when = "=$D$2" if d == "launch" else d if isinstance(d, date) else f"=$D$2+MOD(4-WEEKDAY($D$2),7)+1+{d}"
        vals = [r["n"], when, f'=TEXT(B{i},"ddd")', r["time"], r["title"], r["kind"], r["lang"], r["where"], r["status"].name, r["caption"], "No",
                f'=IF(B{i}<$D$2,"Skip: v2 is not out yet","")']
        for c, v in enumerate(vals, 1):
            x = ws.cell(i, c, v)
            x.font, x.alignment, x.border = font(bold=c in (2, 5)), Alignment(vertical="top", wrap_text=True), Border(bottom=line)
            if r["day"] == POOSAM:
                x.fill = PatternFill("solid", fgColor="FFF3C4")
        ws.cell(i, 2).number_format = "d mmm yyyy"
        ws.row_dimensions[i].height = 150
    for c, w in zip("ABCDEFGHIJKL", (5, 14, 7, 10, 26, 9, 10, 26, 22, 70, 9, 22)):
        ws.column_dimensions[c].width = w
    dv = DataValidation(type="list", formula1='"No,Yes"', allow_blank=False)
    ws.add_data_validation(dv)
    dv.add(f"K6:K{5 + len(rows)}")
    ws.freeze_panes = "F6"
    ws.auto_filter.ref = f"A5:L{5 + len(rows)}"
    ws.page_setup.orientation, ws.page_setup.fitToWidth, ws.page_setup.fitToHeight = "landscape", 1, 0
    ws.sheet_properties.pageSetUpPr.fitToPage = True
    out = ROOT / "posting-calendar.xlsx"
    wb.save(out)
    # Phone previews show only stored results, which openpyxl does not write: put them beside each formula.
    with zipfile.ZipFile(out) as z:
        parts = {n: z.read(n) for n in z.namelist()}
    name = "xl/worksheets/sheet1.xml"
    x = parts[name].decode("utf-8")
    for i, r in enumerate(rows, 6):
        for cell, value, text in ((f"B{i}", (r["when"] - date(1899, 12, 30)).days, False), (f"C{i}", f"{r['when']:%a}", True), (f"L{i}", "Skip: v2 is not out yet" if r["when"] < release else "", True)):
            x = re.sub(rf'<c r="{cell}"( s="\d+")?[^>]*>(<f>.*?</f>)<v ?/?>(?:</v>)?</c>',
                       lambda m: f'<c r="{cell}"{m[1] or ""}{" t=" + chr(34) + "str" + chr(34) if text else ""}>{m[2]}<v>{value}</v></c>', x)
    parts[name] = x.encode("utf-8")
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        for n, data in parts.items():
            z.writestr(n, data)


def thumb(f):
    im = Image.open(f).convert("RGB")
    im.thumbnail((420, 640))
    b = io.BytesIO()
    im.save(b, "JPEG", quality=82)
    return "data:image/jpeg;base64," + base64.b64encode(b.getvalue()).decode()


def pdf(rows, release):
    esc = lambda s: html.escape(s).replace("\n", "<br>")
    day = lambda d: f"{d:%a} {d.day} {d:%b}"
    pic = lambda r: thumb(next(f for f in r["files"] if f.suffix != ".mp4"))
    table = "".join(f'<tr class="{"fest" if r["day"] == POOSAM else ""}"><td>{r["n"]}</td><td><b>{day(r["when"])}</b></td><td>{r["time"]}</td>'
                    f'<td>{esc(r["title"])}</td><td>{r["kind"]}</td><td>{r["lang"]}</td></tr>' for r in rows)
    cards = "".join(f"""<section class="{'fest' if r['day'] == POOSAM else ''}"><img src="{pic(r)}"><div>
        <h2><em>{r['n']}</em> {esc(r['title'])}</h2><p class="when">{day(r['when'])}, {r['time']}</p><p>{r['kind']} in {r['lang']}. {esc(r['where'])}.</p>
        <p class="small">WhatsApp Status the same day: the status picture in the folder.</p><p class="cap">{esc(r['caption'])}</p></div></section>""" for r in rows)
    page = f"""<meta charset="utf-8"><style>
        @font-face {{ font-family: AT; src: url(fonts/anek-tamil-tamil-wght-normal.woff2); font-weight: 100 800; unicode-range: U+0B80-0BFF, U+200C-200D; }}
        @font-face {{ font-family: AT; src: url(fonts/anek-tamil-latin-wght-normal.woff2); font-weight: 100 800; unicode-range: U+0-2FF, U+2000-206F; }}
        @page {{ size: A5; margin: 11mm 10mm; }} body {{ font: 9.5pt/1.4 AT, Arial; color: #14224a; margin: 0; }}
        h1 {{ font-size: 22pt; line-height: 1.1; margin: 0 0 4pt; color: #177a34; }} h2 {{ font-size: 13pt; margin: 0; line-height: 1.2; }} p {{ margin: 3pt 0; }}
        em {{ font-style: normal; background: #177a34; color: #fff; border-radius: 9pt; padding: 0 6pt; }}
        table {{ width: 100%; border-collapse: collapse; font-size: 8.2pt; line-height: 1.25; margin-top: 4pt; }} td, th {{ text-align: left; padding: 1.75pt 4pt; border-bottom: .5pt solid #d5ddd5; }}
        th {{ background: #177a34; color: #fff; }} tr.fest td, section.fest {{ background: #fff3c4; }}
        section {{ display: flex; gap: 10pt; padding: 8pt 6pt; border-bottom: .7pt solid #cfd8cf; break-inside: avoid; }} section > div {{ flex: 1; min-width: 0; }}
        img {{ width: 78pt; align-self: flex-start; border-radius: 6pt; }} .when {{ font-weight: 700; color: #c0261c; font-size: 11pt; }} .small {{ font-size: 8pt; color: #555; }}
        .cap {{ background: #f1f7ef; border-radius: 5pt; padding: 5pt 7pt; font-size: 8.7pt; overflow-wrap: anywhere; }} .fest .cap {{ background: #fff; }}
        .note {{ background: #f1f7ef; border-radius: 6pt; padding: 6pt 9pt; margin: 6pt 0; }} ul {{ margin: 3pt 0; padding-left: 13pt; }} .next {{ break-before: page; }}</style>
        <h1>Thiruppugazh v2<br>posting calendar</h1>
        <p class="note">These dates assume v2 is live on Google Play by <b>{day(release)} {release.year}</b>. That day is a suggestion. If it changes, type the real day in the spreadsheet and every date moves, except Thai Poosam.</p>
        <table><tr><th>No</th><th>Date</th><th>Time</th><th>What</th><th>Kind</th><th>Language</th></tr>{table}</table>
        <div class="next"><h1>How to use it</h1><ul>
        <li><b>Do not post anything before v2 is on Google Play.</b> These show features the store version does not have yet.</li>
        <li>Every post has a folder with the same number: the video or poster, its cover, the picture for WhatsApp Status, and the caption to copy.</li>
        <li>Instagram and Facebook posts can be scheduled in Meta Business Suite, and YouTube in YouTube Studio. WhatsApp Status has to be posted by hand.</li>
        <li>Links in an Instagram caption cannot be tapped. Put the Google Play link in the profile too.</li>
        <li>Keep the voice credit in the Listen captions: its licence asks for it.</li>
        <li>Times are IST and only a starting point. After two weeks, look at when your own followers are active and move the times.</li>
        <li>The captions are a draft. Please read the Tamil once before scheduling.</li></ul></div>
        {cards}
        <section><div><h2>After the last post</h2><p>Look at which three videos people watched and shared most. Post those again after a month, with a new caption.</p></div></section>"""
    tmp = HERE / "calendar.tmp.html"
    tmp.write_text(page, "utf-8")
    try:
        with sync_playwright() as p:
            b = p.chromium.launch(channel="chrome")
            pg = b.new_page()
            pg.goto(tmp.as_uri())
            pg.evaluate("document.fonts.ready")
            pg.pdf(path=str(ROOT / "posting-calendar.pdf"), prefer_css_page_size=True, print_background=True)
            b.close()
    finally:
        tmp.unlink()


def drive(rows):
    """Made afresh each time; everything in it is a copy."""
    if DRIVE.exists():
        shutil.rmtree(DRIVE)
    for r in rows:
        d = DRIVE / "Posts" / r["folder"]
        d.mkdir(parents=True)
        for f in r["files"]:
            shutil.copy2(f, d / (("cover - " if f.suffix == ".jpg" else "") + f.name))
        shutil.copy2(r["status"], d / f"WhatsApp status - {r['status'].name}")
        (d / "caption.txt").write_text(r["caption"], "utf-8-sig")
    for a, b in (("posters", "All posters"), ("status", "All status pictures"), ("store", "Google Play pictures")):
        shutil.copytree(ROOT / a, DRIVE / b)
    for f in ("posting-calendar.pdf", "posting-calendar.xlsx"):
        shutil.copy2(ROOT / f, DRIVE / f)


if __name__ == "__main__":
    release = date.fromisoformat(sys.argv[1])
    rows = build(release)
    if "folder" not in sys.argv:
        sheet(rows, release)
        pdf(rows, release)
    if "calendar" not in sys.argv:
        drive(rows)
    print(len(rows), "posts,", rows[0]["when"], "to", rows[-1]["when"])
