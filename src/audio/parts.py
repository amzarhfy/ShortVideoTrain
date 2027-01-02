"""Part 2 and Part 3 from the shots of script 005: each gets its own order, timing, sound and file, for TikTok and YouTube alike.

    EPISODE=005 PY src/audio/parts.py 2            after `produce.py --film` -> renders/post-005/part2.mp4
    EPISODE=005 PY src/audio/parts.py 3            -> renders/post-006/part3.mp4
    EPISODE=005 PY src/audio/parts.py 2 --sound    new sound on the finished picture: a minute instead of six
    EPISODE=005 PY src/audio/parts.py 2 --check    only the timing and the music list
"""
import json
import sys

import mix
import voices
from voices import FPS, OUT, ROOT, load

LIMIT = 179  # seconds; YouTube calls a vertical video a Short up to 180
# part: (shots in order, music, beds). Music and beds of mix.py are kept where a part has both their first and their last shot;
# the ones here are for shots that only follow each other in this part.
PARTS = {
    "2": ([*range(1, 45), 80, 81, 45, 82, 83, 46, 84, 85, 86, 87],
          [(81, 83, "Reign Supreme", 0, 0)],          # its start is set below: the swell ends on the reveal
          [(45, 45, "amb_storm", 0, -9), (83, 83, "amb_storm", 4, 1)]),
    "3": ([88, 34, 35, 83, 46, *range(47, 80)],        # a hook and a short reminder, then the years
          [(88, 35, "Darkest Child", 0, -3)],
          [(34, 35, "Deep Noise", 30, -12), (83, 46, "amb_storm", 0, -10)]),
}


def move(shot, n, by):
    """The shot as number n, `by` seconds earlier."""
    t = lambda x: x if x is None else round(x - by, 3)
    return shot | {"n": n, "start": t(shot["start"]), "end": t(shot["end"]), "clip_start": t(shot["clip_start"]), "clip_end": t(shot["clip_end"]),
                   "words": [w | {"start": t(w["start"]), "end": t(w["end"])} for w in shot["words"]],
                   "captions": [c | {"start": t(c["start"]), "end": t(c["end"])} for c in shot["captions"]],
                   "mouth": [[t(a), t(b)] for a, b in shot["mouth"]]}


part = sys.argv[1]
order, music, beds = PARTS[part]
full, shots, at = {s["n"]: s for s in load()[0]}, [], 0
for n in order:
    s = move(full[n], len(shots) + 1, full[n]["start"] - at)
    at = s["end"] = round(at + round((full[n]["end"] - full[n]["start"]) * FPS) / FPS, 3)
    shots.append(s)
new = {n: i for i, n in enumerate(order, 1)}
assert len(new) == len(order) and 61 < at <= LIMIT, f"{at:.1f}s"
if part == "2":
    music = [(*m[:3], 59.5 - (shots[new[83] - 1]["start"] - shots[new[81] - 1]["start"]), m[4]) for m in music]
span = lambda plan: [(new[a], new[b], *rest) for a, b, *rest in plan if a in new and b in new and new[a] <= new[b]]
if part == "3":  # only a reminder here: the part's own ending must stay the loudest
    mix.CUES = [(n, at_s, name, db - 5 * (n == 83)) for n, at_s, name, db in mix.CUES]
mix.CUES = [(new[n], *rest) for n, *rest in mix.CUES if n in new]
mix.MUSIC, mix.BEDS = span(mix.MUSIC + music), span(mix.BEDS + beds)
print(f"part {part}: {len(shots)} shots, {at:.2f}s")
print(", ".join(dict.fromkeys(f'"{m[2]}"' for m in mix.MUSIC + mix.BEDS if not m[2].startswith("amb_"))))

if "--check" not in sys.argv:
    here, out = OUT / f"part{part}", ROOT / f"renders/post-00{int(part) + 3}/part{part}.mp4"
    here.mkdir(exist_ok=True)
    out.parent.mkdir(parents=True, exist_ok=True)
    voices.TIMELINE, mix.OUT, mix.captions.OUT = here / "timeline.json", here, here
    voices.TIMELINE.write_text(json.dumps({"fps": FPS, "duration": at, "shots": shots}, ensure_ascii=False), "utf-8")
    if "--sound" in sys.argv:
        old = out.rename(out.with_suffix(".old.mp4"))
        mix.ffmpeg("-i", old, "-i", mix.soundtrack(load()[0]), "-map", "0:v", "-map", "1:a", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", out)
        old.unlink()
        print(out, *mix.loudness(out))
    else:
        joined = ROOT / "renders/sections" / voices.EPISODE / "joined.mp4"
        length = float(mix.subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", joined], capture_output=True, text=True, check=True).stdout)
        if abs(length - max(s["end"] for s in full.values())) > 0.1:
            raise SystemExit(f"{joined.name} is {length:.1f}s, not the whole film: run produce.py --film without --shots first")
        runs = []  # [first, last + 1) frames of the joined film
        for n in order:
            a, b = (round(full[n][k] * FPS) for k in ("start", "end"))
            if runs and runs[-1][1] == a:
                runs[-1][1] = b
            else:
                runs.append([a, b])
        inputs = [x for a, b in runs for x in ("-ss", f"{max(0, a - 0.5) / FPS:.4f}", "-i", joined)]
        cut = "".join(f"[{i}:v]trim=end_frame={b - a},setpts=N/{FPS}/TB[v{i}];" for i, (a, b) in enumerate(runs))
        mix.ffmpeg(*inputs, "-filter_complex", cut + "".join(f"[v{i}]" for i in range(len(runs))) + f"concat=n={len(runs)}:v=1[v]", "-map", "[v]",
                   "-r", FPS, "-c:v", "libx264", "-threads", "4", "-crf", "12", "-preset", "ultrafast", here / "cut.mp4")
        mix.captions.write.__defaults__ = (None, here / "captions.ass")
        mix.mix(here / "cut.mp4", None, out)
        (here / "cut.mp4").unlink()
