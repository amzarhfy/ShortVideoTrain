"""Final MP4: picture + voices + music + effects + captions, 1080x1920, 30 fps, H.264 and AAC.

    PY src/audio/mix.py VIDEO --shots A-B -o renders/out.mp4
    PY src/audio/mix.py       --shots A-B -o renders/out.mp4     plain background instead of a video

VIDEO must start on the first frame of shot A; its own sound is dropped, and if it is short its last
frame is held. The whole soundtrack is mastered every time and a section is cut out of it, so sections
made alone match each other in level and music.
"""
import argparse, json, math, re, subprocess, urllib.parse, urllib.request
from array import array
from pathlib import Path

import captions, sounds
from voices import AUDIO, EPISODE, FPS, OUT, ROOT, SR, load, read_wav, write_wav

LUFS = -15       # master target
DUCK = -8        # music under speech, dB, on top of the level below
FADE = 0.25      # seconds for the music to dip and come back

# Kevin MacLeod, incompetech.com, CC BY 4.0: free for commercial use, but docs/CREDITS.md must go in the video's description
TRACK_URL = "https://incompetech.com/music/royalty-free/mp3-royaltyfree/"
TRACKS = AUDIO / "tracks"  # shared by every episode
# first shot, last shot, track, where in the track to start (s), dB. Every track is brought to the same loudness first.
MUSIC = [
    (1, 9, "Marty Gots a Plan", 0, -6),
    (10, 16, "Sneaky Snitch", 0, -7),
    (17, 22, "Heartbreaking", 0, -7),
    (23, 29, "Stay the Course", 0, -6),
    # shot 30, the reveal, has no music
    (31, 35, "Reign Supreme", 42.5, -3),  # its swell peaks at 59.5-60.5 s: time that to the Seamstress's last word
]
# shot, seconds from its start, effect, dB
CUES = [
    (3, 0.35, "balloon", -9),
    (4, 0.25, "snip", -15),
    (4, 0.62, "snip", -17),
    (5, 0.7, "balloon", -11),
    (6, 0.75, "balloon", -14),
    (10, -0.22, "whoosh", -13),
    (13, 0.3, "balloon", -13),
    (14, 0.45, "snip", -5),
    (14, 0.95, "whoosh", -19),
    (16, 3.85, "snip", -7),
    (17, -0.22, "whoosh", -15),
    (19, -0.22, "whoosh", -17),
    (20, -0.22, "whoosh", -17),
    (23, -0.22, "whoosh", -13),
    (23, 0.0, "murmur", -19),
    (25, 1.1, "whoosh", -14),
    (26, 0.05, "gasp", -9),
    (26, 0.35, "murmur", -15),
    (30, 0.3, "balloon", -8),
    (30, 0.6, "boom", -5),
    (30, 1.5, "heartbeat", -8),
    (30, 2.3, "heartbeat", -8),
    (32, 0.1, "murmur", -18),
    (32, 0.5, "heartbeat", -11),
    (32, 1.5, "heartbeat", -11),
    (33, 1.9, "heartbeat", -10),
    (34, 0.1, "heartbeat", -9),
    (34, 1.95, "heartbeat", -8),
    (34, 4.25, "heartbeat", -7),
    (35, 0.1, "snip", -7),
    (35, 3.15, "snip", -4),
    (35, 3.25, "boom", -3),
]

if EPISODE == "005":
    MUSIC = [
        (1, 3, "Hidden Agenda", 0, -6),
        # shot 4, the page cut in half, has no music
        (5, 18, "Marty Gots a Plan", 0, -8),
        (19, 24, "Unseen Horrors", 0, -5),
        (25, 30, "Bittersweet", 0, -7),
        (31, 32, "Unseen Horrors", 30, -6),
        (33, 34, "Bittersweet", 40, -6),
        (35, 43, "Hush", 0, -5),
        (44, 45, "Reign Supreme", 53.1, -3),  # the swell, at 60 s, lands as her dress finishes turning red
        # shot 46, the Seamstress standing in the silence, has no music
        (47, 49, "Sneaky Snitch", 0, -7),
        (50, 55, "Heartbreaking", 0, -7),
        (56, 58, "Hidden Agenda", 0, -6),
        (59, 64, "Heartbreaking", 30, -6),
        (65, 69, "Echoes of Time v2", 0, -6),
        (71, 77, "Heartbreaking", 60, -6),
    ]
    CUES = [
        (4, 0.3, "snip", -4), (4, 0.45, "whoosh", -14), (12, 0.25, "snip", -6), (12, 0.4, "balloon", -14),
        (14, 0.3, "balloon", -12), (14, 1.3, "snip", -8), (15, 0.3, "balloon", -12), (15, 1.25, "snip", -8),
        (18, -0.22, "whoosh", -17), (20, 0.0, "boom", -8), (22, 0.3, "heartbeat", -9), (22, 1.3, "heartbeat", -8),
        (29, 1.3, "snip", -15), (33, 0.0, "murmur", -20), (35, 0.4, "balloon", -8), (35, 1.5, "heartbeat", -9),
        (36, 0.9, "heartbeat", -10), (38, -0.22, "whoosh", -13), (38, 1.0, "snip", -5), (39, 0.1, "whoosh", -12),
        (39, 1.2, "gasp", -8), (40, 0.1, "murmur", -15),
        (43, 0.35, "balloon", -11), (43, 0.51, "balloon", -13), (43, 0.67, "balloon", -14), (43, 0.83, "balloon", -15), (43, 0.5, "gasp", -9),
        (44, 0.1, "whoosh", -12), (44, 1.4, "heartbeat", -10), (44, 2.6, "heartbeat", -8), (44, 3.7, "heartbeat", -7),
        (45, -0.2, "whoosh", -8), (45, 0.35, "whoosh", -9), (45, 0.9, "whoosh", -8), (45, 0.9, "boom", -7), (45, 1.45, "whoosh", -8), (45, 2.0, "whoosh", -7), (45, 2.55, "whoosh", -7),
        (46, 0.0, "boom", -3), (46, 2.3, "heartbeat", -9),
        (49, 2.0, "snip", -7), (58, 0.2, "boom", -10), (63, 0.3, "balloon", -10), (66, 0.1, "whoosh", -16),
        (70, 0.4, "snip", -10), (70, 0.5, "boom", -6), (77, 0.4, "balloon", -9), (77, 1.6, "heartbeat", -8), (79, 2.0, "snip", -4), (79, 2.1, "boom", -4),
    ]


def db(x):
    return 10 ** (x / 20)


def ffmpeg(*args, **kw):
    run = subprocess.run(["ffmpeg", "-hide_banner", "-y", *map(str, args)], capture_output=True, text=True, **kw)
    if run.returncode:
        raise SystemExit(run.stderr[-2000:])
    return run.stderr


def loudness(path):
    """(integrated LUFS, true peak dB)"""
    log = ffmpeg("-i", path, "-map", "0:a", "-af", "ebur128=peak=true", "-f", "null", "-").rsplit("Summary:", 1)[1]
    return float(re.search(r"I:\s*(\S+) LUFS", log)[1]), float(re.search(r"Peak:\s*(\S+) dBFS", log)[1])


def track(name, start, seconds):
    """That part of the track at -20 LUFS, as stereo samples. Downloads the track the first time."""
    mp3 = TRACKS / f"{name}.mp3"
    if not mp3.exists():
        TRACKS.mkdir(parents=True, exist_ok=True)
        data = urllib.request.urlopen(TRACK_URL + urllib.parse.quote(mp3.name), timeout=60).read()
        mp3.write_bytes(data)
    cut = TRACKS / "cut.wav"
    ffmpeg("-ss", start, "-t", seconds, "-i", mp3, "-ar", SR, "-ac", 2, cut)
    gain = db(-20 - loudness(cut)[0])
    return [s * gain for s in read_wav(cut)]


def stems(shots):
    """voice.wav, music.wav and effects.wav for the whole video."""
    frames = round(shots[-1]["end"] * SR)
    voice = array("h", bytes(2 * frames))
    for s in shots:
        if s["clip"]:
            clip, at = read_wav(ROOT / s["clip"]), round(s["clip_start"] * SR)
            voice[at:at + len(clip)] = clip
    write_wav(OUT / "voice.wav", voice)

    # music level every 10 ms: 0 dB, or DUCK from just before speech until just after it
    talk = [(s["clip_start"], s["clip_end"]) for s in shots if s["clip"]]
    under = [max(0.0, max(1 - max(a - t / 100, t / 100 - b, 0) / FADE for a, b in talk)) for t in range(frames // (SR // 100) + 2)]
    music = array("d", bytes(16 * frames))
    for first, last, name, begin, level in MUSIC:
        a, b = round(shots[first - 1]["start"] * SR), round(shots[last - 1]["end"] * SR)
        loop = track(name, begin, (b - a) / SR + 0.1)
        for i in range(a, b):
            if (i - a) % 480 == 0:
                gain = db(level + DUCK * under[i // 480]) * min(1, (i - a + 480) / SR / 0.15, (b - i) / SR / 0.3)
            j = (i - a) * 2 % len(loop)
            music[2 * i] = loop[j] * gain
            music[2 * i + 1] = loop[j + 1] * gain
    write_wav(OUT / "music.wav", music, 2)

    fx = array("d", bytes(8 * frames))
    for n, offset, name, level in CUES:
        at, gain = round((shots[n - 1]["start"] + offset) * SR), db(level)
        for i, s in enumerate(read_wav(sounds.DIR / f"{name}.wav")):
            if 0 <= at + i < frames:
                fx[at + i] += s * gain
    write_wav(OUT / "effects.wav", fx)


def soundtrack(shots):
    """renders/audio/soundtrack.wav, mastered with one fixed gain and a limiter."""
    if any(not (sounds.DIR / f"{n}.wav").exists() for n in sounds.EFFECTS):
        sounds.build()
    stems(shots)
    room = "aecho=0.9:0.9:31|47|71:0.22|0.16|0.1"   # a little space, so the synths are less dry than the voice
    ffmpeg("-i", OUT / "voice.wav", "-i", OUT / "music.wav", "-i", OUT / "effects.wav", "-filter_complex",
           f"[0]pan=stereo|c0=c0|c1=c0[v];[1]{room}[m];[2]pan=stereo|c0=c0|c1=c0,{room}[e];"
           "[v][m][e]amix=3:normalize=0:duration=first", "-c:a", "pcm_f32le", OUT / "premaster.wav")
    gain, out = LUFS - loudness(OUT / "premaster.wav")[0], OUT / "soundtrack.wav"
    for _ in range(3):   # the limiter takes a little loudness back, so correct for it
        ffmpeg("-i", OUT / "premaster.wav", "-af", f"volume={gain}dB,aresample=192000,"
               "alimiter=limit=-2.5dB:attack=3:release=60:level=disabled,aresample=48000,"
               f"afade=out:st={shots[-1]['end'] - 0.5}:d=0.5", "-c:a", "pcm_s16le", out)
        gain += LUFS - loudness(out)[0]
    return out


def mix(video, shots, out):
    audio = soundtrack(load()[0])
    _, start, end = load(shots)
    length = end - start
    captions.write(shots, OUT / "captions.ass")
    if video:
        have = float(json.loads(subprocess.run(
            ["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "json", str(video)],
            capture_output=True, text=True, check=True).stdout)["format"]["duration"])
        if have < length - 0.1:
            print(f"warning: {video} is {have:.2f}s but the shots last {length:.2f}s; holding its last frame")
        source = ["-i", Path(video).resolve()]
    else:
        source = ["-f", "lavfi", "-i", f"color=0x6f8fa8:s=1080x1920:r={FPS}"]
    out = Path(out).resolve()
    out.parent.mkdir(parents=True, exist_ok=True)
    # run inside OUT so the ass filter gets a bare file name: C: would need escaping
    ffmpeg(*source, "-ss", f"{start:.3f}", "-i", audio, "-filter_complex",
           "[0:v]scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,setsar=1,"
           f"fps={FPS},tpad=stop=-1:stop_mode=clone,ass=captions.ass[v]",
           "-map", "[v]", "-map", "1:a", "-frames:v", round(length * FPS), "-t", f"{length:.3f}",
           "-c:v", "libx264", "-threads", "4", "-preset", "medium", "-crf", "18", "-pix_fmt", "yuv420p",
           "-c:a", "aac", "-b:a", "192k", "-ar", SR, "-movflags", "+faststart", out, cwd=OUT)
    lufs, peak = loudness(out)
    print(f"{out}  {length:.2f}s  {lufs} LUFS  true peak {peak} dB")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("video", nargs="?")
    ap.add_argument("--shots", help="A-B; default all")
    ap.add_argument("-o", "--out", default=OUT / "mix.mp4")
    a = ap.parse_args()
    mix(a.video, a.shots, a.out)
