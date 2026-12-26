"""Renders the videos. Needs Playwright with Chrome, and ffmpeg.

python video.py [name ...]                 -> ../videos/<name>.mp4   (name: quiz-ta, app-en-wide ...)
python video.py --stills <folder> <seconds,...|every> [name ...]
python video.py --audio [name ...]         replaces only the sound
"""
import json
import re
import subprocess
import sys
import tempfile
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

from playwright.sync_api import sync_playwright

from stills import HERE, serve

FPS, WORKERS = 30, 6
REELS = json.loads((HERE / "reels.json").read_text("utf-8"))
OUT = HERE.parent / "videos"
ALL = [f"{r}-{lang}" + ("-wide" if f == "wide" else "") for r, s in REELS.items() for f in s["formats"] for lang in ("ta", "en")]


def capture(job):
    """Save (name, seconds, file) frames in one browser."""
    s, base = serve()
    with sync_playwright() as p:
        browser = p.chromium.launch(channel="chrome")
        page, current, errors = browser.new_page(), None, []
        page.on("pageerror", lambda e: errors.append(str(e)))
        for name, t, file in job:
            if name != current:
                reel, lang, *wide = name.split("-")
                page.set_viewport_size({"width": 1920, "height": 1080} if wide else {"width": 1080, "height": 1920})
                page.goto(f"{base}video.html?reel={reel}&lang={lang}&fmt={'wide' if wide else 'tall'}")
                assert page.evaluate("ready") == REELS[reel]["length"]
                current = name
            page.evaluate("t => draw(t)", t)
            page.screenshot(path=file, type="jpeg", quality=95)
            if errors:
                raise RuntimeError(f"{name} at {t}: {errors[0]}")
        browser.close()
    s.shutdown()


def run(jobs):
    size = -(-len(jobs) // WORKERS)
    with ProcessPoolExecutor(WORKERS) as pool:
        list(pool.map(capture, [jobs[i:i + size] for i in range(0, len(jobs), size)]))


def sound(reel, folder):
    """Put together, then brought to -16 LUFS (louder would flatten the plucks) with one fixed gain and a limiter."""
    raw, wav = f"{folder}/{reel}-raw.wav", f"{folder}/{reel}.wav"
    if not Path(wav).exists():
        subprocess.run([sys.executable, "-I", str(HERE / "music.py"), reel, raw], check=True)
        log = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", raw, "-af", "ebur128", "-f", "null", "-"],
                             capture_output=True, text=True, check=True).stderr
        gain = -16 - float(re.findall(r"I:\s+(-?[\d.]+) LUFS", log)[-1])
        subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", raw, "-af",
                        f"volume={gain}dB,aresample=192000,alimiter=limit=0.84:level=false,aresample=48000", wav], check=True)
    return wav


def main(args):
    screens = HERE.parent / "capture/screens"
    (HERE / "shots.json").write_text(json.dumps(sorted(
        f.relative_to(screens).with_suffix("").as_posix() for f in screens.rglob("*.json"))), "utf-8")
    OUT.mkdir(exist_ok=True)
    if args[:1] == ["--stills"]:
        folder, when, names = Path(args[1]), args[2], args[3:] or ALL
        folder.mkdir(parents=True, exist_ok=True)

        def times(n):
            if when == "every":
                return [i / 2 + 0.4 for i in range(REELS[n.split("-")[0]]["length"] * 2)]
            return [float(x) for x in when.split(",")]

        run([(n, t, str(folder / f"{n}-{t:05.2f}.jpg")) for n in names for t in times(n)])
        return
    with tempfile.TemporaryDirectory() as tmp:
        if args[:1] == ["--audio"]:
            for n in args[1:] or ALL:
                new = f"{tmp}/{n}.mp4"
                subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", str(OUT / f"{n}.mp4"), "-i", sound(n.split("-")[0], tmp),
                                "-map", "0:v", "-map", "1:a", "-c:v", "copy", "-c:a", "aac", "-b:a", "256k",
                                "-movflags", "+faststart", new], check=True)
                (OUT / f"{n}.mp4").write_bytes(Path(new).read_bytes())
            return
        for n in args or ALL:                            # one at a time, so a stopped run keeps what is finished
            reel = n.split("-")[0]
            length, folder = REELS[reel]["length"], Path(tmp) / n
            folder.mkdir()
            run([(n, f / FPS, f"{folder}/{f:04d}.jpg") for f in range(length * FPS)])
            subprocess.run(["ffmpeg", "-y", "-v", "error", "-framerate", str(FPS), "-i", f"{folder}/%04d.jpg", "-i", sound(reel, tmp),
                            "-c:a", "aac", "-b:a", "256k", "-c:v", "libx264", "-preset", "medium", "-crf", "18",
                            "-vf", "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p", "-colorspace", "bt709",
                            "-color_primaries", "bt709", "-color_trc", "bt709", "-movflags", "+faststart",
                            "-t", str(length), str(OUT / f"{n}.mp4")], check=True)
            for f in folder.iterdir():
                f.unlink()
            print(n, "done", flush=True)


if __name__ == "__main__":
    main(sys.argv[1:])
