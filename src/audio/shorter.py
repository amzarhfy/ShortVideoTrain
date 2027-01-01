"""A YouTube Shorts version of a finished episode: leaves whole shots out, so the rest keeps its pace, and mixes the sound again.

    EPISODE=005 PY src/audio/shorter.py            after produce.py has made the full video -> renders/final-005-youtube.mp4
    EPISODE=005 PY src/audio/shorter.py --check    only the new timing, without the video
"""
import json
import sys

import mix
import voices
from voices import FPS, OUT, ROOT, load

LIMIT = 179  # seconds; YouTube calls a vertical video a Short up to 180
SKIP = {"005": {8, 14, 15, 16, 17, 18, 24, 50, 63, 68}}[voices.EPISODE]


def move(shot, n, by):
    """The shot as number n, `by` seconds earlier."""
    t = lambda x: x if x is None else round(x - by, 3)
    return shot | {"n": n, "start": t(shot["start"]), "end": t(shot["end"]), "clip_start": t(shot["clip_start"]), "clip_end": t(shot["clip_end"]),
                   "words": [w | {"start": t(w["start"]), "end": t(w["end"])} for w in shot["words"]],
                   "captions": [c | {"start": t(c["start"]), "end": t(c["end"])} for c in shot["captions"]],
                   "mouth": [[t(a), t(b)] for a, b in shot["mouth"]]}


def shorten(shots):
    """(the kept shots, retimed; {old number: new number})"""
    out, new, cut = [], {}, 0
    for s in shots:
        if s["n"] in SKIP:
            cut += s["end"] - s["start"]
        else:
            new[s["n"]] = len(out) + 1
            out.append(move(s, len(out) + 1, cut))
    return out, new


full = load()[0]
shots, new = shorten(full)
length = shots[-1]["end"]
assert all(abs(a["end"] - b["start"]) < 0.002 for a, b in zip(shots, shots[1:])) and shots[0]["start"] == 0
assert length <= LIMIT, f"{length:.1f}s: leave out more shots"
mix.CUES = [(new[n], *rest) for n, *rest in mix.CUES if n in new]
span = lambda plan: [(min(kept), max(kept), *rest) for a, b, *rest in plan if (kept := [new[n] for n in range(a, b + 1) if n in new])]
mix.MUSIC, mix.BEDS = span(mix.MUSIC), span(mix.BEDS)
print(f"{len(shots)} of {len(full)} shots, {length:.2f}s")

if "--check" not in sys.argv:
    joined, here = ROOT / "renders/sections" / voices.EPISODE / "joined.mp4", OUT / "youtube"
    here.mkdir(exist_ok=True)
    keep = "+".join(f"between(n,{round(s['start'] * FPS)},{round(s['end'] * FPS) - 1})" for s in full if s["n"] in new)
    mix.ffmpeg("-i", joined, "-vf", f"select='{keep}',setpts=N/{FPS}/TB", "-an", "-r", FPS, "-c:v", "libx264", "-threads", "4", "-crf", "14", "-preset", "fast", here / "cut.mp4")
    voices.TIMELINE, mix.OUT, mix.captions.OUT = here / "timeline.json", here, here
    voices.TIMELINE.write_text(json.dumps({"fps": FPS, "duration": length, "shots": shots}, ensure_ascii=False), "utf-8")
    mix.captions.write.__defaults__ = (None, here / "captions.ass")
    mix.mix(here / "cut.mp4", None, ROOT / f"renders/final-{voices.EPISODE}-youtube.mp4")
