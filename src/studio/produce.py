"""The finished video from the shots: films it in short sections, joins them, then adds sound and captions with mix.py.

PY src/studio/produce.py                                          whole video -> renders/final.mp4
PY src/studio/produce.py --shots 1-6 -o renders/test.mp4          part of it
PY src/studio/produce.py --check                                  self-check, without Studio
After a crash run the same command again: finished sections in renders/sections/ are kept. A section's file name holds a
code for its shots' timing, their part of the scene file and every other .luau file, so changing any of them films it again. Only stage, scene and face.luau are
installed by this; after changing another .luau file, run that file in Studio first.
"""
import argparse
import hashlib
import json
import re
import subprocess
import sys

from mcp import ROOT, Studio
from play import DIRECTOR, HERE, LOCAL, SLOW, film, install, shot_times
from voices import EPISODE, FPS, load

SCENE = HERE / LOCAL["Scene"]
SECTIONS = ROOT / "renders/sections" if EPISODE == "004" else ROOT / "renders/sections" / EPISODE
LONGEST = 5.5  # seconds of finished video filmed in one go: Studio stops a recording at 30 s, and it runs 5x slower
SETTLE = 15   # seconds on the first shot before filming: interior lights need up to 8, after Play has loaded the town


def split(shots, slow):
    """Lists of shots to film in one go. Lights need seconds to settle in a new set, so each set starts a section, and so
    does each shot in `slow`."""
    out = []
    for before, s in zip([None] + shots, shots):
        if (not before or s["set"] != before["set"] or s["n"] in slow
                or frames(out[-1] + [s]) > LONGEST * FPS):
            out.append([])
        out[-1].append(s)
    return out


def seamstress_shots():
    """Her face is blank when she has just been placed, and every shot places its actors again."""
    return {n for n, text in scenes().items() if '"Seamstress"' in text}


def scenes():
    """{shot: its part of the scene file}; 0 is everything before the first shot."""
    top, *parts = SCENE.read_text("utf-8").split("\nscene[")
    out = {0: top}
    for p in parts:  # a shot can have more lines later in the file
        n = int(p.split("]")[0])
        out[n] = out.get(n, "") + p
    return out


def frames(shots):
    return round(shots[-1]["end"] * FPS) - round(shots[0]["start"] * FPS)


def section_file(shots, code):
    """Named after everything that changes the picture. Only lengths count, so a section that just moves is kept."""
    jobs = json.dumps([shot_times(s) | {"start": 0, "stop": frames([s])} for s in shots])
    jobs = json.loads(jobs, parse_float=lambda x: round(float(x), 2))  # times in the timeline are rounded, so they wobble by 1 ms
    key = hashlib.sha1((code + json.dumps(jobs)).encode()).hexdigest()[:10]
    return SECTIONS / f"{shots[0]['n']:02d}-{shots[-1]['n']:02d}-{key}.mp4"


def exact(path, need):
    """Decode the file: True if it has exactly the frames needed, on time (joining adds under 1 ms a section). Reports repeated frames."""
    log = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-xerror", "-threads", "2", "-i", path, "-vf",
                          "showinfo=checksum=0,mpdecimate,showinfo=checksum=0", "-fps_mode", "passthrough", "-f", "null", "-"],
                         capture_output=True, text=True).stderr
    times, kept = (re.findall(rf"showinfo_{i} .* pts_time:(\S+)", log) for i in (0, 2))
    print(f"{path.name}: {len(times)} of {need} frames, {len(times) - len(kept)} repeated", flush=True)
    return len(times) == need and all(abs(float(t) - i / FPS) < 0.01 for i, t in enumerate(times))


def join(files, need):
    out, names = SECTIONS / "joined.mp4", SECTIONS / "joined.txt"
    names.write_text("".join(f"file '{f.name}'\n" for f in files), "utf-8")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-i", names, "-c", "copy", out], check=True)
    if not exact(out, need):
        raise SystemExit(f"{out} doesn't match the timeline")
    return out


def produce(chosen, out, only_film=False):
    shots = load(chosen)[0]
    scene = scenes()
    code = DIRECTOR + str(SLOW) + scene[0] + "".join(f.read_text("utf-8") for f in sorted(HERE.glob("*.luau")) if not f.name.startswith("scene"))
    # split the whole video and then choose, so a part shares its sections with the full video
    plan = [p for p in ([s for s in part if s in shots] for part in split(load()[0], seamstress_shots())) if p]
    files = [section_file(p, code + "".join(scene[s["n"]] for s in p)) for p in plan]
    todo = [(p, f) for p, f in zip(plan, files) if not (f.exists() and exact(f, frames(p)))]
    print(f"{len(plan)} sections, to film: " + (", ".join(f.name[:5] for _, f in todo) or "none"), flush=True)
    if todo:
        SECTIONS.mkdir(parents=True, exist_ok=True)
        with Studio() as st:
            for part, file in todo:
                jobs, half = [shot_times(s) for s in part], SECTIONS / "unfinished.mp4"
                install(st, jobs)
                film(st, jobs, half, SETTLE)
                if not exact(half, frames(part)):
                    raise SystemExit(f"shots {file.name[:5]}: the recording is incomplete; run this again, or lower LONGEST")
                half.replace(file)
    video = join(files, frames(shots))
    if only_film:
        return
    subprocess.run([sys.executable, ROOT / "src/audio/mix.py", video, "--shots", f"{shots[0]['n']}-{shots[-1]['n']}", "-o", out], check=True)


def check():
    def shot(n, start, end, where="street", **more):
        return {"n": n, "start": round(start / FPS, 3), "end": round(end / FPS, 3), "set": where, "mode": None} | more

    shots = [shot(1, 0, 70), shot(2, 70, 165), shot(3, 165, 166), shot(4, 166, 500, "office"), shot(5, 500, 531, "office"),
             shot(6, 531, 600), shot(7, 600, 650)]
    parts = split(shots, {7})
    assert [[s["n"] for s in p] for p in parts] == [[1, 2], [3], [4], [5], [6], [7]]  # full, set, longer than LONGEST, set, face
    assert [frames(p) for p in parts] == [165, 1, 334, 31, 69, 50] and sum(map(frames, parts)) == frames(shots) == 650

    def talk(at, end=40, word=0.417):
        t = at / FPS
        return [shot(8, at, at + end, mode="dialogue", clip_start=round(t, 3), clip_end=round(t + 1.234, 3),
                     mouth=[[round(t + 0.25, 3), round(t + word, 3)]])]
    same = section_file(talk(0), "a")
    assert all(section_file(talk(at), "a") == same for at in range(1, 90))  # moved, not changed
    assert same not in (section_file(talk(0), "b"), section_file(talk(0, end=41), "a"), section_file(talk(0, word=0.5), "a"))
    assert EPISODE != "004" or seamstress_shots() == {34, 35}
    print("ok")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--shots", help="A-B; default all")
    ap.add_argument("-o", "--out", default=ROOT / ("renders/final.mp4" if EPISODE == "004" else f"renders/final-{EPISODE}.mp4"))
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--film", action="store_true", help="only film and join; src/audio/parts.py does the rest for episode 005")
    a = ap.parse_args()
    check() if a.check else produce(a.shots, a.out, a.film)
