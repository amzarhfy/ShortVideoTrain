"""Voice clips and the timeline for one episode: EPISODE=005 picks the script, 004 is the default.
Episode 004 lives in renders/audio, later ones in renders/audio/005 and so on.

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
    clip_start, clip_end  when the clip plays, or null. The script's lead_s (silence) comes before clip_start,
                          gap and hold_s after clip_end
    words[]               {text, start, end}
    captions[]            {text, start, end}; one at a time, inside the shot
    mouth[]               [open_from, open_to] pairs; closed at all other times. Steps of 1/12 s.
                          Given for narration too, so check `mode` before using it
"""
import argparse, array, difflib, hashlib, json, math, os, random, re, subprocess, wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
EPISODE = os.environ.get("EPISODE", "004")  # which script everything works on
SCRIPT = next((ROOT / "scripts").glob(f"{EPISODE}-*.json"))
AUDIO = ROOT / "renders/audio"  # raw recordings, shared by every episode
OUT = AUDIO if EPISODE == "004" else AUDIO / EPISODE
TIMELINE = OUT / "timeline.json"
FPS, SR = 30, 48000

END_CARD = 0.8    # after the last line, room for the cut to black
MAX_PAUSE = 0.4   # longer pauses inside a line are shortened to this, or to the script's pause_s

# Both engines come with VoiceStudio (github.com/debpalash/VoiceStudio); its app can stay closed. VoxCPM2's weights are
# Apache-2.0, so videos may earn money; VoiceStudio's default model is non-commercial, so don't switch to it.
ENGINE = Path(os.path.expandvars(r"%APPDATA%/OmniVoice/engines/voxcpm2/voxcpm2/.venv/Scripts/python.exe"))  # runs speak.py
LISTENER = Path(os.path.expandvars(r"%APPDATA%/VoiceStudio/runtime/project/.venv/Scripts/python.exe"))  # runs hear.py
NARRATOR = OUT / "narrator.mp3"  # the user's own recording of every narrator line in order, at normal speed; until it exists, a stand-in speaks
THREADS = "4"  # of 14: this laptop has crashed under heavy load
# speed (raises the pitch with it, like the viral narrator: a deep voice at 1.4x), level dB
STYLE = {"narrator": (1.4, 0), "juno": (1.0, 0), "mayor": (1.0, 0), "mom": (1.0, -1.5), "dad": (1.0, -1), "seamstress": (1.0, 0), "whisper": (1.0, 0),
         "clara": (1.1, 0), "edmund": (1.0, 0), "boy": (1.0, 0), "baker": (1.0, 0), "doctor": (1.0, 0)}
# What each character says once, to make the sample that every later line copies the voice from.
SAMPLE = {
    "juno": "I don't really talk about it. People get weird. But honestly? Nobody knows anything.",
    "mayor": "My dear friends, what a splendid morning! Do sit down, and tell me everything.",
    "mom": "You should eat something before you go. I left the warm one on the table for you.",
    "dad": "Come here, kiddo. Look at that sky. We'll go down to the water tomorrow, I promise.",
    "seamstress": "Hello, little one. Such a pretty thread you have. Hold still for me, won't you?",
    "edmund": "Good morning. I was told the finest tailor in town works here. They never said she was beautiful.",
    "boy": "My mom said I have to go home now. But can I see the big scissors first?",
}
SEED = {"narrator": 7, "baker": 7, "doctor": 7, "edmund": 7, "boy": 7, "whisper": 51, "juno": 41, "mayor": 7, "mom": 7, "dad": 7, "seamstress": 7}
# Episode 101: everybody is an adult in their twenties, except the father
STYLE |= {"nell": (1.0, 0), "tavi": (1.0, 0), "tavi_father": (1.0, 0)}
SAMPLE |= {
    "nell": "So, I fell off the bed again. It's fine. I was smiling the whole way down.",
    "tavi": "I had a whole sentence ready. Then you said hello, and now I can't remember any of it.",
    "tavi_father": "Sit. Eat your soup. You can look at that telephone when the bowl is empty.",
}
SEED |= {"nell": 7, "tavi": 7, "tavi_father": 7}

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


def cached(*key):
    (AUDIO / "raw").mkdir(parents=True, exist_ok=True)
    return AUDIO / "raw" / (hashlib.sha1("|".join(map(str, key)).encode()).hexdigest()[:12] + ".wav")


def sample(who, look):
    """The job for one clip in a voice made up from a description; it fixes that character's voice for every line."""
    return {"text": SAMPLE[who], "how": look, "ref": None, "seed": SEED[who],
            "out": str(cached("sample", who, look, SAMPLE[who], SEED[who]))}


def speak(text, who, look, direction, redo=False):
    """The job for one acted line, cached by everything that changes the sound."""
    if who not in SAMPLE:  # a voice with one line says it straight from its description
        return {"text": text, "how": look, "ref": None, "seed": SEED[who], "out": str(cached(text, look, SEED[who]))}
    voice = sample(who, look)["out"]
    raw = cached(text, Path(voice).name, direction, "float32")
    if redo:
        for old in (raw, raw.with_suffix(".json")):
            old.unlink(missing_ok=True)
    return {"text": text, "how": direction, "ref": voice, "seed": random.randrange(10**6) if redo else 11, "out": str(raw)}


def record(jobs):
    """Make the clips that don't exist yet."""
    if not all(Path(j["out"]).exists() for j in jobs):
        engine(ENGINE, "speak.py", jobs, THREADS)


def hear(jobs):
    """Time the words in the clips that have no times yet."""
    if not all(Path(j["out"]).with_suffix(".json").exists() for j in jobs):
        engine(LISTENER, "hear.py", jobs)


def engine(python, script, jobs, *args):
    todo = AUDIO / "raw/jobs.json"
    todo.write_text(json.dumps(jobs), "utf-8")
    subprocess.run([python, "-W", "ignore", "-u", ROOT / "src/audio" / script, todo, *args], check=True,
                   env={**os.environ, "HF_HUB_OFFLINE": "1", "PYTHONUTF8": "1"})


def narration(lines):
    """Cut the narrator's recording into one clip per line; {shot: job} like speak() gives. lines = {shot: text}"""
    whole = cached("narration", hashlib.sha1(NARRATOR.read_bytes()).hexdigest())
    if not whole.exists():
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", NARRATOR, "-ar", str(SR), "-ac", "1", whole], check=True)
    text = " ".join(lines.values())
    hear([{"text": text, "out": str(whole)}])
    words = script_words(text, json.loads(whole.with_suffix(".json").read_text("utf-8")))
    samples, step = read_wav(whole), SR // 100
    loud = rms_bins(samples, step)
    cuts, i = [0], 0
    for line in list(lines.values())[:-1]:  # cut in the middle of the longest quiet spell between two lines
        i += len(line.split())
        a, b = (round(sum(words[k][1:]) * 50) for k in (i - 1, i))
        best = run = (a, a)
        for j in range(a, b):
            run = (run[0], j + 1) if loud[j] < max(loud) * 0.03 else (j + 1, j + 1)
            best = max(best, run, key=lambda r: r[1] - r[0])
        if best[0] == best[1]:
            raise SystemExit(f"{NARRATOR.name}: no pause after {line!r}")
        cuts.append(sum(best) // 2)
    jobs, i = {}, 0
    for (n, line), a, b in zip(lines.items(), cuts, cuts[1:] + [round(words[-1][2] * 100) + 30]):
        raw, i, first = whole.with_name(f"{whole.stem}-{n:02d}.wav"), i + len(line.split()), i
        write_wav(raw, samples[a * step:b * step])
        raw.with_suffix(".json").write_text(json.dumps([[w, max(0, x - a / 100), y - a / 100] for w, x, y in words[first:i]]), "utf-8")
        jobs[n] = {"text": line, "out": str(raw)}
    return jobs


def timed(raw, speed, tempo=1.0):
    """Cleaned samples at the final speed and [word, start, end] of each word heard in them."""
    wav = raw.with_name(raw.stem + "-clean.wav")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", raw, "-af",
                    f"aresample={SR},asetrate={SR * speed:.0f},aresample={SR},atempo={tempo},highpass=f=70,acompressor=threshold=-22dB:ratio=3:attack=4:release=90",
                    "-ar", str(SR), "-ac", "1", wav], check=True)
    return read_wav(wav), [[w, a / speed / tempo, b / speed / tempo] for w, a, b in json.loads(raw.with_suffix(".json").read_text("utf-8"))]


def tighten(samples, words, pause=MAX_PAUSE):
    """Trim both ends and shorten long inner pauses, moving the word times to match."""
    step = SR // 100
    loud = rms_bins(samples, step)
    speech = [i for i, r in enumerate(loud) if r > max(loud) * 0.05]  # quieter is breath
    first, last = max(0, speech[0] - 3), min(len(loud), speech[-1] + 7)
    # recognised words can start early; the first sound shows by how much
    late = min(0.12, max(0, speech[0] / 100 - words[0][1]))
    cuts = [(0, first)]
    for a, b in zip(speech, speech[1:]):
        extra = b - a - round(pause * 100)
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

    def onset(t):
        """A word said to start inside a pause starts when the sound comes back."""
        for a, b in zip(speech, speech[1:]):
            if b - a > 12 and a / 100 - 0.05 < t < b / 100:
                return b / 100
        return t
    return out, [[w, move(onset(a + late)), move(max(b + late, onset(a + late) + 0.05))] for w, a, b in words]


def level(samples, db):
    """Same speech loudness for every voice, then the acted offset. Short fades stop clicks."""
    loud = rms_bins(samples, SR // 100)
    active = [r for r in loud if r > max(loud) * 0.1]
    gain = 32768 * 10 ** ((-19 + db) / 20) / math.sqrt(sum(r * r for r in active) / len(active))
    fade = SR // 200
    n = len(samples)
    return [s * gain * min(1, i / fade, (n - 1 - i) / fade) for i, s in enumerate(samples)]


def script_words(line, spoken):
    """Give the script's own tokens the times of the words that were heard; fill in any that were misheard."""
    plain = lambda w: re.sub(r"\W", "", w).lower()
    tokens = line.split()
    times = [None] * len(tokens)
    match = difflib.SequenceMatcher(None, [plain(t) for t in tokens], [plain(w[0]) for w in spoken], False)
    for a, b, n in match.get_matching_blocks():
        for i in range(n):
            times[a + i] = spoken[b + i][1:]
    hit = sum(t is not None for t in times) / len(tokens)
    if hit < 0.6:
        print(f"  CHECK {line!r}: heard {' '.join(w[0] for w in spoken)!r}")
    i = 0
    while i < len(tokens):  # share each unheard stretch out by word length
        if times[i] is None:
            j = i
            while j < len(tokens) and times[j] is None:
                j += 1
            start = times[i - 1][1] if i else spoken[0][1]
            stop = max(start, times[j][0] if j < len(tokens) else spoken[-1][2])
            size = sum(len(t) for t in tokens[i:j])
            for k in range(i, j):
                end = start + (stop - start) * len(tokens[k]) / size
                times[k], start, size, = [start, end], end, size - len(tokens[k]) or 1
            i = j
        i += 1
    return [[t, a, b] for t, (a, b) in zip(tokens, times)]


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
    """Room to breathe after a line, in seconds."""
    if after is None:
        return END_CARD
    if shot["set"] != after["set"]:
        return 0.5
    if shot["line"].endswith(","):  # the sentence carries on in the next shot
        return 0.2
    return 0.3 if shot["speaker"] == after["speaker"] else 0.4


def build(shots_arg=None):
    script = json.loads(SCRIPT.read_text("utf-8"))
    src = script["shots"]
    redo = range(0)
    if shots_arg:
        a, b = parse_shots(shots_arg, len(src))
        redo = range(a, b + 1)
    (OUT / "clips").mkdir(parents=True, exist_ok=True)
    look = {who: c["voice"] for who, c in script["cast"].items()}
    actor = lambda who: script["cast"][who].get("as", who)  # "as" borrows another character's voice
    told = narration({n: s["line"] for n, s in enumerate(src, 1) if s["speaker"] == "narrator"}) if NARRATOR.exists() else {}
    acted = {n: speak(s.get("say", s["line"]), actor(s["speaker"]), look[actor(s["speaker"])], s.get("act", ""), n in redo)
             for n, s in enumerate(src, 1) if s["line"] and n not in told}
    record([sample(who, look[who]) for who in SAMPLE if look.get(who)] + list(acted.values()))
    hear(list(acted.values()))
    lines = told | acted
    shots, t = [], 0.0
    r3 = lambda x: round(x, 3)
    for n, s in enumerate(src, 1):
        shot = {"n": n, "start": r3(t), "end": None, "set": s["set"], "speaker": s["speaker"], "mode": None,
                "line": s["line"], "clip": None, "clip_start": None, "clip_end": None,
                "words": [], "captions": [], "mouth": []}
        length, lead = s["hold_s"], s.get("lead_s", 0)
        if s["line"]:
            shot["mode"] = "narration" if s["speaker"] in ("narrator", "whisper") or s.get("vo") else "dialogue"
            clip, spoken = tighten(*timed(Path(lines[n]["out"]), STYLE[s["speaker"]][0], s.get("tempo", 1)), s.get("pause_s", MAX_PAUSE))
            clip = level(clip, STYLE[s["speaker"]][1] + s.get("db", 0))
            path = OUT / "clips" / f"{n:02d}-{s['speaker']}.wav"
            write_wav(path, clip)
            talk = len(clip) / SR
            length += lead + talk + gap(s, src[n] if n < len(src) else None)
            said = t + lead
            words = [[w, said + a, said + min(b, talk)] for w, a, b in script_words(s["line"], spoken)]
            shot.update(clip=path.relative_to(ROOT).as_posix(), clip_start=r3(said), clip_end=r3(said + talk),
                        words=[{"text": w, "start": r3(a), "end": r3(b)} for w, a, b in words],
                        mouth=[[r3(said + a), r3(said + b)] for a, b in mouth(clip)])
        end = math.ceil((t + length) * FPS - 1e-6) / FPS
        if s["line"]:
            groups = chunks(words)
            starts = [said] + [g[0][1] for g in groups[1:]]
            loud = rms_bins([round(x) for x in clip], SR // 100)
            heard = [i for i, r in enumerate(loud) if r > max(loud) * 0.05]
            for i in range(1, len(groups)):  # after a pause, a caption comes with the sound, which word times can miss
                back = [said + b / 100 for a, b in zip(heard, heard[1:]) if b - a > 12 and 0.05 < starts[i] - said - b / 100 < 0.3]
                if groups[i - 1][-1][0][-1] in ",.?!" and back:
                    starts[i] = back[-1]
            stops = starts[1:] + [min(end, said + talk + 0.3)]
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
