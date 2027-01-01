"""Voice clips and renders/audio/timeline.json for scripts/004.

    PY src/audio/voices.py                 missing clips + the whole timeline
    PY src/audio/voices.py --shots 10-16   also re-record those lines; this can move every
                                           later shot, so not once animation is timed to it

timeline.json always covers every shot; captions.py and mix.py cut out --shots A-B themselves.
Times are seconds from the start of the whole video. For a section that starts at shot A,
subtract shots[A-1].start.

timeline.json
  fps, duration
  shots[]                 contiguous: shot n ends exactly where n+1 starts, both on a 1/30 s frame
    n                     shot number, from 1, same order as the script
    start, end
    set                   copied from the script
    speaker               "" for a silent shot
    mode                  "dialogue" = the speaker's mouth moves; "narration" = voice-over, mouth shut;
                          null = silent
    line                  the script's text
    clip                  WAV path relative to the repo, or null
    clip_start, clip_end  when the clip plays, or null. Gap and hold_s come after clip_end
    words[]               {text, start, end}
    captions[]            {text, start, end}; one at a time, inside the shot
    mouth[]               [open_from, open_to] pairs; closed at all other times. Steps of 1/12 s.
                          Given for narration too, so check `mode` before using it
"""
import argparse, array, asyncio, hashlib, json, math, re, subprocess, wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCRIPT = ROOT / "scripts/004-the-one-who-never-lied.json"
OUT = ROOT / "renders/audio"
TIMELINE = OUT / "timeline.json"
FPS, SR = 30, 48000

NARRATION = {*range(1, 10), 15, 23}  # the script doesn't mark voice-over; these are Juno telling the story
END_CARD = 0.8    # after the last line, room for the cut to black
MAX_PAUSE = 0.26  # longer pauses inside a line are shortened to this

# rate %, pitch Hz, level dB
STYLE = {
    "narration": (30, 8, 0),
    "juno": (8, 20, 0),
    "mayor": (-6, -10, 0),
    "mom": (-12, -34, -1.5),
    "dad": (-8, -6, -1),
}
# Acting for single lines: added to the speaker's style.
LINE = {
    8: (-6, -4, 0),      # flat
    10: (10, 16, 0),     # big welcome
    12: (-10, -12, 0),   # deadpan
    13: (-16, 6, 0),     # milks it
    15: (-14, -6, 0),    # shocked
    16: (-4, -14, 0),    # cold
    18: (-10, -8, -1),
    20: (-16, 0, -1),
    23: (-16, -6, 0),
    24: (-4, 8, 0),
    25: (6, 6, 1),
    27: (12, 14, 1),     # furious
    28: (-14, -16, -2),  # as near to a whisper as edge-tts gets
    29: (4, -6, 0),      # certain
    31: (-22, 10, -1.5), # tearful
    33: (-12, -4, 0),
}


def parse_shots(text, count):
    a, _, b = (text or f"1-{count}").partition("-")
    a, b = int(a), int(b or a)
    if not 1 <= a <= b <= count:
        raise SystemExit(f"--shots {text}: use A-B within 1-{count}")
    return a, b


def load(shots=None):
    """(the chosen shots, when they start, when they end)"""
    every = json.loads(TIMELINE.read_text("utf-8"))["shots"]
    a, b = parse_shots(shots, len(every))
    return every[a - 1:b], every[a - 1]["start"], every[b - 1]["end"]


def read_wav(path):
    with wave.open(str(path)) as w:
        return array.array("h", w.readframes(w.getnframes()))


def write_wav(path, samples, channels=1):
    with wave.open(str(path), "wb") as w:
        w.setparams((channels, 2, SR, 0, "NONE", ""))
        w.writeframes(array.array("h", (max(-32767, min(32767, round(s))) for s in samples)).tobytes())


def rms_bins(samples, step):
    return [math.sqrt(sum(s * s for s in samples[i:i + step]) / len(samples[i:i + step]))
            for i in range(0, len(samples), step)]


def synth(text, voice, rate, pitch, redo):
    """Raw speech and word timings, cached by everything that changes the sound."""
    import edge_tts
    raw = OUT / "raw"
    raw.mkdir(parents=True, exist_ok=True)
    key = hashlib.sha1(f"{text}|{voice}|{rate}|{pitch}".encode()).hexdigest()[:12]
    mp3, meta = raw / f"{key}.mp3", raw / f"{key}.json"
    if redo or not meta.exists():
        async def run():
            audio, words = b"", []
            talk = edge_tts.Communicate(text, voice, rate=f"{rate:+d}%", pitch=f"{pitch:+d}Hz", boundary="WordBoundary")
            async for part in talk.stream():
                if part["type"] == "audio":
                    audio += part["data"]
                elif part["type"] == "WordBoundary":
                    words.append([part["text"], part["offset"] / 1e7, (part["offset"] + part["duration"]) / 1e7])
            mp3.write_bytes(audio)
            meta.write_text(json.dumps(words), "utf-8")
        asyncio.run(run())
    wav = mp3.with_suffix(".wav")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", mp3, "-af",
                    "highpass=f=80,acompressor=threshold=-22dB:ratio=3:attack=4:release=90",
                    "-ar", str(SR), "-ac", "1", wav], check=True)
    return read_wav(wav), json.loads(meta.read_text("utf-8"))


def tighten(samples, words):
    """Trim both ends and shorten long inner pauses, moving the word times to match."""
    step = SR // 100
    loud = rms_bins(samples, step)
    speech = [i for i, r in enumerate(loud) if r > max(loud) * 0.03]
    first, last = max(0, speech[0] - 3), min(len(loud), speech[-1] + 7)
    # edge-tts reports words early (0.05 s, 0.1 s for the mayor's voice); the first sound shows by how much
    late = min(0.12, max(0, speech[0] / 100 - words[0][1]))
    cuts = [(0, first)]
    for a, b in zip(speech, speech[1:]):
        extra = b - a - round(MAX_PAUSE * 100)
        if extra > 0:
            mid = (a + b - extra) // 2
            cuts.append((mid, mid + extra))
    cuts.append((last, len(loud)))
    out, pos = array.array("h"), 0
    for a, b in cuts:
        out.extend(samples[pos * step:a * step])
        pos = b

    def move(t):
        return max(0.0, t - sum(min(max(t * 100 - a, 0), b - a) for a, b in cuts) / 100)
    return out, [[w, move(a + late), move(b + late)] for w, a, b in words]


def level(samples, db):
    """Same speech loudness for every voice, then the acted offset. Short fades stop clicks."""
    loud = rms_bins(samples, SR // 100)
    active = [r for r in loud if r > max(loud) * 0.1]
    gain = 32768 * 10 ** ((-19 + db) / 20) / math.sqrt(sum(r * r for r in active) / len(active))
    fade = SR // 200
    n = len(samples)
    return [s * gain * min(1, i / fade, (n - 1 - i) / fade) for i, s in enumerate(samples)]


def script_words(line, spoken):
    """Give the script's own tokens (with punctuation) the timings of the spoken words."""
    plain = lambda s: re.sub(r"\W", "", s).lower()
    out, spoken = [], list(spoken)
    for token in line.split():
        got, start, end = "", None, None
        while len(got) < len(plain(token)):
            word, a, end = spoken.pop(0)
            got, start = got + plain(word), a if start is None else start
        assert got == plain(token), f"{line!r}: heard {got!r} for {token!r}"
        out.append([token, start, end])
    assert not spoken, f"{line!r}: extra words {spoken}"
    return out


WEAK = {"a", "an", "the", "and", "or", "he", "to", "on", "in", "my", "your", "you're", "where", "is", "so"}


def chunks(words, limit=22):   # 22 letters is about 800 px, clear of TikTok's buttons
    """Caption phrases of 2-5 words: break at punctuation, then split what is too long."""
    size = lambda ws: len(" ".join(w[0] for w in ws))

    def split(p):
        if len(p) == 1 or len(p) <= 5 and size(p) <= limit:
            return [p]
        cut = min(range(2, len(p) - 1) if len(p) > 3 else [1],
                  key=lambda i: (abs(size(p[:i]) - size(p[i:])) + 8 * (p[i - 1][0].lower() in WEAK), -i))
        return split(p[:cut]) + split(p[cut:])

    out, cur = [], []
    for i, w in enumerate(words):
        cur.append(w)
        if w[0][-1] in ",.?!" or i == len(words) - 1:
            # a lone word after a comma ("sweetheart.") joins the phrase before it if that fits
            if len(cur) == 1 and out and out[-1][-1][0][-1] == "," and size(out[-1] + cur) <= limit:
                out[-1] += cur
            else:
                out += split(cur)
            cur = []
    return out


def mouth(samples):
    """Open where a 1/12 s step is loud for the clip and not a dip between syllables."""
    loud = rms_bins(samples, SR // 12)
    top, out, run = sorted(loud)[int(len(loud) * 0.9)], [], 0
    for i, r in enumerate(loud):
        near = loud[max(0, i - 1):i + 2]
        is_open = r > top * 0.25 and r >= 0.85 * sum(near) / len(near) and run < 3
        run = run + 1 if is_open else 0
        if is_open:
            if out and out[-1][1] == i:
                out[-1][1] = i + 1
            else:
                out.append([i, i + 1])
    return [[a / 12, min(b / 12, len(samples) / SR)] for a, b in out]


def gap(shot, after):
    if after is None:
        return END_CARD
    if shot["set"] != after["set"]:
        return 0.28
    if shot["line"].endswith(",") or not after["line"]:
        return 0.1
    return 0.16 if shot["speaker"] == after["speaker"] else 0.22


def build(shots_arg=None):
    script = json.loads(SCRIPT.read_text("utf-8"))
    src = script["shots"]
    redo = range(0)
    if shots_arg:
        a, b = parse_shots(shots_arg, len(src))
        redo = range(a, b + 1)
    (OUT / "clips").mkdir(parents=True, exist_ok=True)
    shots, t = [], 0.0
    r3 = lambda x: round(x, 3)
    for n, s in enumerate(src, 1):
        shot = {"n": n, "start": r3(t), "end": None, "set": s["set"], "speaker": s["speaker"], "mode": None,
                "line": s["line"], "clip": None, "clip_start": None, "clip_end": None,
                "words": [], "captions": [], "mouth": []}
        length = s["hold_s"]
        if s["line"]:
            shot["mode"] = "narration" if n in NARRATION else "dialogue"
            base = STYLE["narration" if n in NARRATION else s["speaker"]]
            rate, pitch, db = (x + y for x, y in zip(base, LINE.get(n, (0, 0, 0))))
            raw, spoken = synth(s["line"], script["cast"][s["speaker"]]["voice"], rate, pitch, n in redo)
            clip, spoken = tighten(raw, spoken)
            clip = level(clip, db)
            path = OUT / "clips" / f"{n:02d}-{s['speaker']}.wav"
            write_wav(path, clip)
            talk = len(clip) / SR
            length += talk + gap(s, src[n] if n < len(src) else None)
            words = [[w, t + a, t + min(b, talk)] for w, a, b in script_words(s["line"], spoken)]
            shot.update(clip=path.relative_to(ROOT).as_posix(), clip_start=r3(t), clip_end=r3(t + talk),
                        words=[{"text": w, "start": r3(a), "end": r3(b)} for w, a, b in words],
                        mouth=[[r3(t + a), r3(t + b)] for a, b in mouth(clip)])
        end = math.ceil((t + length) * FPS - 1e-6) / FPS
        if s["line"]:
            groups = chunks(words)
            starts = [t] + [g[0][1] for g in groups[1:]]
            stops = starts[1:] + [min(end, t + talk + 0.3)]
            shot["captions"] = [{"text": " ".join(w[0] for w in g), "start": r3(a), "end": r3(b)}
                                for g, a, b in zip(groups, starts, stops)]
            print(f"{n:2} {shot['mode']:9} {s['speaker']:6} {talk:5.2f}s {len(words) / talk:4.1f} w/s  "
                  + " / ".join(c["text"] for c in shot["captions"]))
        shot["end"] = r3(end)
        shots.append(shot)
        t = end
    TIMELINE.write_text(json.dumps({"fps": FPS, "duration": r3(t), "shots": shots}, indent=1, ensure_ascii=False), "utf-8")
    print(f"{TIMELINE}  {t:.2f}s")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--shots", help="re-record the lines of shots A-B")
    build(ap.parse_args().shots)
