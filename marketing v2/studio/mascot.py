"""Large mascot pictures with the white sticker edge: python mascot.py (reads Ayilavan_Mascot, writes art/mascot)."""
import os
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3] / "Ayilavan_Mascot"
os.chdir(ROOT)
sys.dont_write_bytecode = True
sys.path.insert(0, "tools")
import packs as P  # noqa: E402
from PIL import Image  # noqa: E402
from stickers import bordered  # noqa: E402

art = P.mood_art()
for letter, items in P.SHEETS.items():
    parts = P.split(P.key(Image.open(P.ROOT / "inbox/06-stickers" / f"sheet-{letter}.png")))
    for (name, _), part in zip(items, parts, strict=False):
        art.setdefault(name, part)
for name in """fan greeting starry laugh wink sparkle cheering winning namaskaram singing listening reading writing calm proud
determined curious surprised searching vanakkam arogara praying super wow love thinking velum-mayilum coming good-morning well-done""".split():
    a = art[name]
    k = 960 / max(a.size)
    a = a.resize((round(a.width * k), round(a.height * k)), Image.LANCZOS)
    sheet = Image.new("RGBA", (a.width + 40, a.height + 40))
    sheet.paste(a, (20, 20))
    bordered(sheet, 13).save(HERE / "art/mascot" / f"{name}.webp", quality=92)
