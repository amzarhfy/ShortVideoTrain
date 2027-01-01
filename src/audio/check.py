"""Self-check of renders/audio/timeline.json.    PY src/audio/check.py

Rules first, then captions against the sound itself: in the finished clips, speech must really begin
where the captions say it does (start of each clip, and after each pause inside one).
"""
import json

from mix import CUES, MUSIC
from sounds import EFFECTS, MUSIC as LOOPS
from voices import FPS, ROOT, SCRIPT, SR, load, read_wav, rms_bins

shots = load()[0]
script = json.loads(SCRIPT.read_text("utf-8"))["shots"]
assert len(shots) == len(script)
t, last_caption, worst, heard = 0, 0, (0, ""), 0
for shot, src in zip(shots, script):
    n = shot["n"]
    assert shot["start"] == t < shot["end"], f"shot {n}: gap or overlap"
    assert abs(shot["end"] * FPS - round(shot["end"] * FPS)) < 0.02, f"shot {n}: not on a frame"
    t = shot["end"]
    assert " ".join(c["text"] for c in shot["captions"]) == src["line"] == shot["line"], f"shot {n}: words missing"
    for c in shot["captions"]:
        assert max(last_caption, shot["start"]) <= c["start"] < c["end"] <= shot["end"], f"shot {n}: caption {c}"
        assert len(c["text"].split()) <= 5 and len(c["text"]) <= 21, f"shot {n}: caption too long {c}"
        last_caption = c["end"]
    if not src["line"]:
        assert shot["clip"] is None and not shot["mouth"] and abs(t - shot["start"] - src["hold_s"]) < 1 / FPS + .002
        continue
    assert shot["start"] <= shot["clip_start"] < shot["clip_end"] <= shot["end"] - src["hold_s"], f"shot {n}: clip"
    edges = [x for pair in shot["mouth"] for x in pair]
    assert edges and edges == sorted(edges) and edges[-1] <= shot["clip_end"] + .002, f"shot {n}: mouth"

    loud = rms_bins(read_wav(ROOT / shot["clip"]), SR // 100)
    on = [i for i, r in enumerate(loud) if r > max(loud) * 0.05]
    onsets = [on[0]] + [b for a, b in zip(on, on[1:]) if b - a > 12]
    starts = [shot["clip_start"] + onsets[0] / 100]
    for c, before in zip(shot["captions"][1:], shot["captions"]):
        if before["text"][-1] in ",.?!":   # a pause is only expected at punctuation
            starts += [x for x in (shot["clip_start"] + o / 100 for o in onsets[1:]) if abs(x - c["start"]) < 0.4][:1]
    for real in starts:
        off = min((c["start"] - real for c in shot["captions"]), key=abs)
        heard += 1
        worst = max(worst, (abs(off), f"shot {n}, {off:+.3f}s"))
assert worst[0] < 0.15, f"caption and speech disagree: {worst[1]}"
for first, last, name, _ in MUSIC:
    assert 1 <= first <= last <= len(shots) and name in LOOPS
for n, offset, name, _ in CUES:
    assert name in EFFECTS and offset < shots[n - 1]["end"] - shots[n - 1]["start"], f"cue {n} {name} is after its shot"
print(f"ok: {len(shots)} shots, {t:.2f}s; {heard} speech onsets heard, worst caption error {worst[1]}")
