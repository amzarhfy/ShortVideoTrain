"""Every sound effect, synthesised here with the standard library, so nothing needs a licence.

    PY src/audio/sounds.py        -> renders/audio/sounds/*.wav (mix.py runs this if they are missing)
"""
import math, random
from array import array

from voices import AUDIO, SR, write_wav

DIR = AUDIO / "sounds"
TAU = 2 * math.pi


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


EFFECTS = {"balloon": balloon, "snip": snip, "whoosh": whoosh, "gasp": gasp, "murmur": murmur,
           "heartbeat": heartbeat, "boom": boom}


def build():
    DIR.mkdir(parents=True, exist_ok=True)
    for name, make in EFFECTS.items():
        x = make(random.Random(11))
        size = max(map(abs, x)) / 0.7   # equal peaks; mix.py sets the real levels
        write_wav(DIR / f"{name}.wav", (s / size * 32767 for s in x))
        print(f"{name:10} {len(x) / SR:5.2f}s")


if __name__ == "__main__":
    build()
