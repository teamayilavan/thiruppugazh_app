"""Renders the store pictures and posters.
python stills.py <out folder> <store|poster|story|wide> <ta|en> [id ...]"""
import functools
import http.server
import sys
import threading
from pathlib import Path

from playwright.sync_api import sync_playwright

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
STORE = "brand path quiz listen words chant search promise".split()
POSTERS = STORE[:5] + "practise chant search temples prayers daily notes lists language backup promise".split()
SIZE = {"store": (1080, 1920), "story": (1080, 1920), "poster": (1080, 1350), "wide": (1024, 500)}


class Quiet(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *_):
        pass


class Server(http.server.ThreadingHTTPServer):
    request_queue_size = 128

    def handle_error(self, *_):  # Chrome hanging up early is harmless; a missing picture fails "ready"
        pass


def serve():
    s = Server(("127.0.0.1", 0), functools.partial(Quiet, directory=str(REPO)))
    threading.Thread(target=s.serve_forever, daemon=True).start()
    return s, f"http://127.0.0.1:{s.server_port}/marketing%20v2/studio/"


def main(out, fmt, lang, *ids):
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    w, h = SIZE[fmt]
    s, base = serve()
    with sync_playwright() as p:
        browser = p.chromium.launch(channel="chrome")
        page = browser.new_page(viewport={"width": w, "height": h})
        page.on("pageerror", lambda e: print("  page error:", e))
        for n, i in enumerate(ids or {"store": STORE, "wide": ["feature"]}.get(fmt, POSTERS), 1):
            page.goto(f"{base}stills.html?id={i}&fmt={fmt}&lang={lang}")
            try:
                page.evaluate("ready")
            except Exception as e:
                print(i, lang, "FAILED", str(e)[:300])
                continue
            page.screenshot(path=str(out / (f"banner-{lang}.png" if fmt == "wide" else f"{n:02d}-{i}-{lang}.png")))
        browser.close()
    s.shutdown()


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main(*sys.argv[1:])
