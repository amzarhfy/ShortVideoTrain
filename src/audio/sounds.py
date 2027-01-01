"""Every music loop and effect, synthesised here with the standard library, so nothing needs a licence.

    PY src/audio/sounds.py        -> renders/audio/sounds/*.wav (mix.py runs this if they are missing)

Loops are stereo and wrap: note tails that pass the end carry on at the start, so they repeat without a seam.
"""
import math, random
from array import array

from voices import OUT, SR, write_wav

DIR = OUT / "sounds"
TAU = 2 * math.pi


def hz(note):
    """'A4' -> 440, 'Eb3', 'F#5'"""
    step = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}[note[0]] + note.count("#") - note.count("b")
    return 440 * 2 ** ((step - 9) / 12 + int(note[-1]) - 4)


def add(track, at, sound, gain=1.0, pan=0.0):
    """Mix a mono sound into an interleaved stereo track, wrapping at the end."""
    left, right = gain * math.cos((pan + 1) * math.pi / 4), gain * math.sin((pan + 1) * math.pi / 4)
    frames = len(track) // 2
    i = int(at * SR)
    for s in sound:
        j = i % frames * 2
        track[j] += s * left
        track[j + 1] += s * right
        i += 1


def lowpass(x, cutoff):
    k, y, out = 1 - math.exp(-TAU * cutoff / SR), 0.0, array("d")
    for s in x:
        y += k * (s - y)
        out.append(y)
    return out


def bandpass(x, freq, q):
    """State-variable filter; freq is a number or a function of time in seconds."""
    low = band = 0.0
    out = array("d")
    for i, s in enumerate(x):
        f = 2 * math.sin(math.pi * min(freq(i / SR) if callable(freq) else freq, SR / 7) / SR)
        low += f * band
        band += f * (s - low - band / q)
        out.append(band / q)
    return out


def noise(rng, secs):
    return array("d", (rng.uniform(-1, 1) for _ in range(int(secs * SR))))


def shape(x, env):
    return array("d", (s * env(i / SR) for i, s in enumerate(x)))


def pluck(rng, freq, secs, bright=2500, damp=0.996):
    """Karplus-Strong string, like a mandolin or nylon guitar."""
    period = SR / freq - 0.5
    n = int(period)
    frac = period - n
    c = (1 - frac) / (1 + frac)   # all-pass tuning for the part of a sample that is left over
    buf = lowpass(noise(rng, (n + 1) / SR), bright)[:n]
    mean = sum(buf) / n
    peak = max(abs(b - mean) for b in buf)
    buf = [(b - mean) / peak for b in buf]
    out, prev, ap_in, ap_out = array("d"), 0.0, 0.0, 0.0
    total = int(secs * SR)
    for i in range(total):
        s = buf[i % n]
        avg = damp * 0.5 * (s + prev)
        prev = s
        ap_out = c * avg + ap_in - c * ap_out
        ap_in = avg
        buf[i % n] = ap_out
        out.append(s * min(1, i / 60, (total - i) / 2000))
    return out


def tone(freq, secs, partials, attack, release, vibrato=0.0):
    """Sum of sines with a slow fade in and out."""
    out = array("d")
    for i in range(int(secs * SR)):
        t = i / SR
        ph = TAU * freq * t + vibrato * math.sin(TAU * 4.6 * t)
        env = min(1, t / attack, (secs - t) / release)
        out.append(env * env * (3 - 2 * env) * sum(a * math.sin(k * ph) for k, a in partials))
    return out


def stereo(secs):
    return array("d", bytes(16 * int(secs * SR)))


# --- music ---------------------------------------------------------------------------------------

def street():
    """16 bars of quick 6/8 in C: guitar bass and off-beat chords under a mandolin tune."""
    rng = random.Random(4)
    eighth = 0.19
    chords = {"C": ("C3", "E4 G4 C5"), "F": ("F2", "F4 A4 C5"), "G": ("G2", "F4 G4 B4"), "Am": ("A2", "E4 A4 C5")}
    bars = "C C F C G G C G C C F C F G C C".split()
    tune = ("E5 . G5 C6 . G5|E5 . D5 C5 . .|A5 . G5 F5 . A5|G5 . . E5 . .|D5 . E5 F5 . D5|B4 . D5 G5 . .|"
            "E5 . F5 G5 . E5|D5 . . . . .|E5 . G5 C6 . G5|E5 . D5 C5 . .|A5 . G5 F5 . A5|G5 . C6 G5 . E5|"
            "F5 . A5 C6 . A5|G5 . F5 D5 . B4|C5 . E5 G5 . E5|C5 . . . . .").split("|")
    track = stereo(len(bars) * 6 * eighth)
    for b, (name, line) in enumerate(zip(bars, tune)):
        root, notes = chords[name]
        t0 = b * 6 * eighth
        for beat in (0, 3):
            add(track, t0 + beat * eighth, pluck(rng, hz(root), 0.9, 900, 0.994), 0.55, -0.1)
        for beat in (2, 5):
            for k, note in enumerate(notes.split()):   # a quick strum
                add(track, t0 + beat * eighth + k * 0.012, pluck(rng, hz(note), 0.35, 1800, 0.985), 0.13, 0.4)
        for beat, note in enumerate(line.split()):
            if note != ".":
                at = t0 + beat * eighth + rng.uniform(-0.006, 0.006)
                add(track, at, pluck(rng, hz(note), 0.9, 3200, 0.993), 0.3 * rng.uniform(0.8, 1), -0.35)
    return track


def uneasy():
    """12 s: a low D that beats against itself, a flat second sliding in, sparse low plucks."""
    rng = random.Random(7)
    track = stereo(12)
    drone = [(1, 1), (2, 0.5), (3, 0.22), (4, 0.1)]
    for start in (0, 6):   # overlapping 8 s swells, so there is no hole where the loop joins
        add(track, start, tone(hz("D2"), 8, drone, 2, 2), 0.3, -0.3)
        add(track, start, tone(hz("D2") * 1.006, 8, drone, 2, 2), 0.3, 0.3)
        add(track, start, tone(hz("A2"), 8, [(1, 1), (2, 0.3)], 2, 2), 0.14)
    add(track, 7, tone(hz("Eb3"), 5, [(1, 1), (2, 0.35), (3, 0.1)], 2.4, 2.4, 0.3), 0.12, 0.2)
    for at, note in ((0, "D3"), (1.5, "F3"), (3, "Eb3"), (4.5, "D3"), (6, "D3"), (7.5, "Ab3"), (9, "G3"), (10.5, "Eb3")):
        add(track, at, pluck(rng, hz(note), 1.6, 700, 0.992), 0.3, 0.15)
    return track


def sad():
    """16 s: Am F C G on a warm pad, with a few soft piano-like notes above it."""
    track = stereo(16)
    warm = [(1, 1), (2, 0.28), (3, 0.1)]
    for i, chord in enumerate(("A2 E3 A3 C4", "F2 C3 A3 C4", "C3 G3 C4 E4", "G2 D3 G3 B3")):
        for k, note in enumerate(chord.split()):
            for detune, pan in ((0.998, -0.5), (1.002, 0.5)):
                add(track, i * 4, tone(hz(note) * detune, 5.4, warm, 1.4, 1.4, 0.15), 0.11, pan * (k + 1) / 4)
    for at, note in ((0.5, "E5"), (2.5, "C5"), (4.5, "A4"), (6.5, "C5"), (8.5, "G4"), (10.5, "E5"), (12.5, "D5"), (14.5, "B4")):
        f = hz(note)
        key = array("d", (min(1, i / 240, (2.4 * SR - i) / 2400) * math.exp(-1.9 * i / SR)
                          * (math.sin(TAU * f * i / SR) + 0.25 * math.exp(-4 * i / SR) * math.sin(2 * TAU * f * i / SR))
                          for i in range(int(2.4 * SR))))
        add(track, at, key, 0.16, 0.1)
    return track


# --- effects (mono) ------------------------------------------------------------------------------

def balloon(rng):
    """Rubber squeak that rises as it stretches, ending in a soft pop."""
    ph, squeak = 0.0, array("d")
    n = int(0.24 * SR)
    for i in range(n):
        x = i / n
        ph += TAU * (480 + 520 * x * x + 25 * math.sin(TAU * 31 * x)) / SR
        rub = 0.65 + 0.35 * math.sin(TAU * 62 * i / SR)
        squeak.append(math.sin(math.pi * x) ** 0.7 * rub * (math.sin(ph) + 0.35 * math.sin(2 * ph) + 0.15 * math.sin(3 * ph)) * 0.45)
    squeak = bandpass([s + 0.15 * m for s, m in zip(squeak, noise(rng, 0.24))], 950, 1.2)
    ph, pop = 0.0, array("d")
    for i in range(int(0.16 * SR)):
        t = i / SR
        ph += TAU * (150 + 330 * math.exp(-t * 45)) / SR
        pop.append(math.sin(ph) * min(1, t / 0.002, (0.16 - t) / 0.02) * math.exp(-t * 32))
    out = array("d", squeak) + array("d", bytes(8 * len(pop)))
    for i, s in enumerate(pop):
        out[n - 1200 + i] += s * 0.9
    return out


def snip(rng):
    """Two blades: a short slide, then the sharp close."""
    out = array("d", bytes(8 * int(0.42 * SR)))
    slide = shape(bandpass(noise(rng, 0.11), lambda t: 2600 + 16000 * t, 1.5), lambda t: math.sin(math.pi * t / 0.11) * 0.5)
    for i, s in enumerate(slide):
        out[i] += s
    for at, gain in ((0.02, 0.35), (0.11, 1)):
        click = shape(bandpass(noise(rng, 0.05), 4200, 1.2), lambda t: math.exp(-t * 130))
        for i, s in enumerate(click):
            out[int(at * SR) + i] += s * gain * 1.6
        for f, a in ((2370, 0.14), (3710, 0.1), (5230, 0.05)):   # the ring of the steel
            for i in range(int(0.28 * SR)):
                t = i / SR
                out[int(at * SR) + i] += gain * a * min(1, t / 0.001, (0.28 - t) / 0.05) * math.exp(-t * 22) * math.sin(TAU * f * t)
    return out


def whoosh(rng):
    d = 0.5
    bell = lambda t: math.sin(math.pi * (t / d) ** 0.8) ** 2
    return lowpass(shape(bandpass(noise(rng, d), lambda t: 350 + 1500 * bell(t), 1.1), bell), 3000)


def breath(rng, secs, rise, formants):
    """One person drawing in air sharply."""
    n = noise(rng, secs)
    env = lambda t: min(1, t / rise) * max(0, 1 - t / secs) ** 1.5
    out = array("d", bytes(8 * len(n)))
    for f, q in formants:
        for i, s in enumerate(bandpass(n, f, q)):
            out[i] += s
    return shape(out, env)


def gasp(rng):
    out = array("d", bytes(8 * int(0.95 * SR)))
    for _ in range(9):
        size = rng.uniform(0.85, 1.25)
        one = breath(rng, rng.uniform(0.4, 0.65), rng.uniform(0.08, 0.16), [(750 * size, 3), (1350 * size, 4), (2700 * size, 4)])
        at, gain = int(rng.uniform(0, 0.16) * SR), rng.uniform(0.5, 1)
        for i, s in enumerate(one):
            out[at + i] += s * gain
    return lowpass(out, 4000)


def murmur(rng):
    """A dozen people muttering no real words, behind a hand."""
    secs = 2.6
    out = array("d", bytes(8 * int(secs * SR)))
    for person in range(12):
        f0 = rng.choice((105, 125, 190, 220)) * rng.uniform(0.9, 1.1)
        t, buf, ph = rng.uniform(0, 0.25), array("d", bytes(8 * len(out))), 0.0
        while t < secs - 0.3:   # syllable by syllable
            d, pitch = rng.uniform(0.11, 0.22), f0 * rng.uniform(0.88, 1.12)
            vowel = rng.uniform(380, 780)
            syl = array("d")
            for i in range(int(d * SR)):
                ph = (ph + pitch / SR) % 1
                syl.append((2 * ph - 1) * math.sin(math.pi * i / SR / d))
            for i, s in enumerate(bandpass(syl, vowel, 4)):
                buf[int(t * SR) + i] += s
            t += d + rng.choice((0.02, 0.04, 0.2))
        for i, s in enumerate(buf):
            out[i] += s
    return lowpass(shape(out, lambda t: min(1, t / 0.4, (secs - t) / 0.9)), 1100)


def thump(f_from, f_to, secs, decay):
    """A drop in pitch. The harmonics are what a phone speaker can play."""
    ph, out = 0.0, array("d")
    for i in range(int(secs * SR)):
        t = i / SR
        ph += TAU * (f_to + (f_from - f_to) * math.exp(-t * 18)) / SR
        out.append((math.sin(ph) + 0.45 * math.sin(2 * ph) + 0.25 * math.sin(3 * ph))
                   * min(1, t / 0.006, (secs - t) / 0.05) * math.exp(-t * decay))
    return out


def heartbeat(rng):
    out = array("d", bytes(8 * int(0.9 * SR)))
    for at, gain in ((0, 1), (0.27, 0.7)):
        for i, s in enumerate(thump(110, 62, 0.35, 13)):
            out[int(at * SR) + i] += s * gain
    return lowpass(out, 500)


def boom(rng):
    air = lowpass(shape(noise(rng, 2.2), lambda t: math.exp(-t * 5)), 260)
    return array("d", (a + 1.6 * b for a, b in zip(thump(130, 44, 2.2, 2.2), air)))


MUSIC = {"street": street, "uneasy": uneasy, "sad": sad}
EFFECTS = {"balloon": balloon, "snip": snip, "whoosh": whoosh, "gasp": gasp, "murmur": murmur,
           "heartbeat": heartbeat, "boom": boom}


def build():
    DIR.mkdir(parents=True, exist_ok=True)
    for name, make in {**MUSIC, **EFFECTS}.items():
        music = name in MUSIC
        x = make() if music else make(random.Random(11))
        # music: all loops equally loud (RMS -24 dBFS); effects: equal peaks. mix.py sets the real levels
        size = math.sqrt(sum(s * s for s in x) / len(x)) * 10 ** (24 / 20) if music else max(map(abs, x)) / 0.7
        write_wav(DIR / f"{name}.wav", (s / size * 32767 for s in x), 2 if music else 1)
        print(f"{name:10} {len(x) / SR / (2 if music else 1):5.2f}s  crest {max(map(abs, x)) / math.sqrt(sum(s * s for s in x) / len(x)):.1f}")


if __name__ == "__main__":
    build()
