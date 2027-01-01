"""Part 2's own sounds, in stereo: an atmosphere for each place and the big effects. Synthesised, so nothing needs a licence;
the whispers are made from the video's own voice clips.

    VOICESTUDIO_PY src/audio/sounds005.py        -> renders/audio/sounds/*.wav (needs numpy and scipy; run it before mix.py;
                                                 names after it make only those)
"""
import sys
import wave
from pathlib import Path

import numpy as np
from scipy.signal import butter, fftconvolve, sosfilt

SR, ROOT = 48000, Path(__file__).resolve().parents[2]
DIR, CLIPS = ROOT / "renders/audio/sounds", ROOT / "renders/audio/005/clips"
rng = np.random.default_rng(5)


def t(secs): return np.arange(int(secs * SR)) / SR
def noise(secs): return rng.standard_normal(int(secs * SR))
def band(x, lo, hi, order=2): return sosfilt(butter(order, [lo, hi], "bandpass", fs=SR, output="sos"), x)
def low(x, f, order=2): return sosfilt(butter(order, f, "lowpass", fs=SR, output="sos"), x)
def high(x, f, order=2): return sosfilt(butter(order, f, "highpass", fs=SR, output="sos"), x)
def decay(secs, rate, attack=0.002): return np.minimum(1, t(secs) / attack) * np.exp(-t(secs) * rate)
def unit(x): return x / (np.abs(x).max() + 1e-9)


def drift(secs, every, lo, hi):
    """A smooth random curve between lo and hi whose end meets its start, for loops."""
    k = max(3, round(secs / every))
    p = rng.uniform(lo, hi, k)
    x = np.arange(int(secs * SR)) / (secs * SR) * k
    i, f = x.astype(int), (1 - np.cos(np.pi * (x % 1))) / 2
    return p[i % k] * (1 - f) + p[(i + 1) % k] * f


def room(x, secs=2.0, wet=0.35, dark=5000):
    """Mono in, stereo out, in a big dark space."""
    n, sides = int(secs * SR), []
    tail = np.exp(-np.arange(n) / SR * 6.9 / secs)
    for _ in range(2):
        echo = np.append(unit(fftconvolve(x, low(rng.standard_normal(n), dark) * tail)), 0) * np.abs(x).max()
        sides.append(np.append(x, np.zeros(n)) * (1 - wet) + echo * wet)
    return np.stack(sides, 1)


def put(out, x, at, gain=1.0):
    a = int(at * SR)
    n = min(len(x), len(out) - a)
    out[a:a + n] += x[:n] * gain


def loop(x, over=1.5):
    """Fold the end over the start, so that it repeats without a seam."""
    n = int(over * SR)
    fade = np.sqrt(np.linspace(0, 1, n))[:, None]
    y = x[:-n].copy()
    y[:n] = y[:n] * fade + x[-n:] * fade[::-1]
    return y


# --- atmospheres: loops -------------------------------------------------------------------------------
def wind(secs=24, lo=180, hi=620, howl=1.0):
    def side():
        n, out = noise(secs), np.zeros(int(secs * SR))
        layers = np.geomspace(lo, hi, 5)
        where = drift(secs, 3.2, 0, 4)
        for i, f in enumerate(layers):   # the howl slides between narrow bands
            out += band(n, f * 0.93, f * 1.07) * np.clip(1 - np.abs(where - i), 0, 1) * howl * 3
        return (out + band(n, 90, 900, 1) * 0.5) * drift(secs, 2.3, 0.35, 1)
    return loop(np.stack([side(), side()], 1))


def amb_night():
    return wind()


def amb_storm():
    x = wind(20, 140, 900, 1.3)
    rumble = np.stack([low(noise(18.5), 130) * drift(18.5, 1.7, 0.2, 1) for _ in range(2)], 1)
    return x + rumble * 2.5


def amb_shop():
    """A clock, and a room that is too quiet."""
    x = np.stack([band(noise(16), 110, 420, 1) * 0.10 for _ in range(2)], 1)
    x = loop(np.concatenate([x, x[:int(1.5 * SR)]]))
    for i in range(16):
        tick = high(noise(0.03) * np.exp(-t(0.03) * 260), 1500) + 0.8 * np.sin(2 * np.pi * (1900 if i % 2 else 1480) * t(0.03)) * np.exp(-t(0.03) * 190)
        put(x, np.stack([tick * 0.55, tick * 0.9], 1), 0.3 + i, 0.5)
    return x


def amb_river():
    def side():
        x = band(noise(18), 250, 1500, 1) * drift(18, 0.7, 0.5, 1) * 0.5
        for _ in range(150):   # bubbles
            d, f = rng.uniform(0.04, 0.12), rng.uniform(280, 900)
            put(x, np.sin(2 * np.pi * (f * t(d) + f * 2 * t(d) ** 2)) * np.hanning(int(d * SR)), rng.uniform(0, 17.8), rng.uniform(0.1, 0.6))
        return x
    return loop(np.stack([side(), side()], 1))


def amb_dread():
    """A low chord that never settles: near-minor seconds, loud enough in the octaves a phone can play."""
    secs, out = 30, []
    for side in range(2):
        x = np.zeros(int(secs * SR))
        for f, g in ((55, 1), (58.27, 0.6), (110, 0.8), (116.5, 0.5), (164.8, 0.45), (220, 0.28), (233, 0.22), (311, 0.12)):
            f = round(f * secs + side) / secs   # whole cycles, so it loops
            ph = rng.uniform(0, 6.28)
            x += g * drift(secs, 4, 0.15, 1) * (np.sin(2 * np.pi * f * t(secs) + ph) + 0.3 * np.sin(4 * np.pi * f * t(secs) + ph))
        out.append(x)
    return np.stack(out, 1)


# --- effects ------------------------------------------------------------------------------------------
def hit():
    """The film-trailer hit."""
    d = 3.2
    fall = np.cumsum(2 * np.pi * (38 + 95 * np.exp(-t(d) * 9)) / SR)
    sub = np.tanh(2.2 * (np.sin(fall) + 0.5 * np.sin(2 * fall) + 0.25 * np.sin(3 * fall))) * decay(d, 1.7)
    crack = low(noise(d), 2600) * decay(d, 16) * 1.3 + low(noise(d), 320) * decay(d, 3.5) * 1.5
    metal = sum(np.sin(2 * np.pi * f * t(d) + i) * decay(d, 2.5 + i * 0.5) for i, f in enumerate((147, 211, 318, 447, 623))) * 0.13
    return room(sub + crack + metal, 2.8, 0.35, 3500)


def riser():
    """Three seconds of climbing that stop dead."""
    d = 3.0
    x = t(d) / d
    sweep = sum(band(noise(d), f * 0.8, f * 1.25) * np.exp(-((x * 5 - i) ** 2) * 1.2) for i, f in enumerate((220, 420, 800, 1500, 2800, 4600)))
    tone = sum(np.sin(np.cumsum(2 * np.pi * f * 2 ** (x * 1.0) / SR)) for f in (110, 116.5, 165, 174.6)) * 0.22
    return np.stack([(sweep * 1.4 + tone * (0.7 + 0.3 * np.sin(2 * np.pi * (5 + 9 * x) * t(d) + s))) * x ** 2.2 for s in (0, 1.5)], 1)


def sting():
    """High strings all bowing the wrong notes at once."""
    d, out = 2.6, []
    for _ in range(2):
        x = np.zeros(int(d * SR))
        for f in (415, 440, 466, 622, 659, 698, 932, 988, 1047):
            f *= rng.uniform(0.992, 1.008)
            ph = np.cumsum(2 * np.pi * f * (1 + 0.006 * np.sin(2 * np.pi * rng.uniform(5, 7) * t(d))) / SR)
            x += sum(np.sin(k * ph) / k for k in range(1, 7)) * rng.uniform(0.5, 1)
        out.append(band(x + noise(d) * 0.5, 300, 5200, 1) * decay(d, 1.5, 0.03) * (0.8 + 0.2 * np.sin(2 * np.pi * 11 * t(d))))
    return sum_stereo(out)


def sum_stereo(sides):
    wet = [room(s, 2.2, 0.4) for s in sides]
    return wet[0] * [1, 0.35] + wet[1] * [0.35, 1]


def swell():
    """A cymbal played backwards, 1.6 s; the scene change goes on its last sample."""
    d = 1.6
    return np.stack([high(noise(d), 1200) * 0.5 * (t(d) / d) ** 3.2 + band(noise(d), 200, 700) * (t(d) / d) ** 2.4 for _ in range(2)], 1)


def thunder():
    d = 4.2
    env = decay(d, 1.1, 0.02) * (0.6 + 0.4 * drift(d, 0.16, 0, 1))
    return room(low(noise(d), 240) * env * 4 + band(noise(d), 300, 2400) * decay(d, 9) * 0.9, 2.5, 0.35, 2500)


def creak():
    """Old wood, slowly: a stick-slip pulse through a few resonances."""
    d = 1.5
    rate = 26 + 46 * np.sin(np.pi * t(d) / d) ** 2 + drift(d, 0.12, -9, 9)
    ph = np.cumsum(rate / SR)
    pulse = (np.diff(np.floor(ph), prepend=0) > 0) * rng.uniform(0.4, 1, len(ph))
    x = sum(band(pulse, f * 0.94, f * 1.06) * g for f, g in ((430, 1), (790, 0.8), (1270, 0.6), (2150, 0.3)))
    return room(unit(x) * np.sin(np.pi * t(d) / d) ** 0.6, 1.4, 0.3)


def knock(f, body=1.0):
    return (np.sin(2 * np.pi * f * t(0.22)) * decay(0.22, 26) + low(noise(0.22), 900) * decay(0.22, 60) * 1.4) * body


def steps():
    """Four slow steps up a wooden stair."""
    x = np.zeros(int(2.3 * SR))
    for i in range(4):
        put(x, knock(92 + 7 * (i % 2)), 0.05 + i * 0.55, 0.7 + 0.1 * i)
        put(x, knock(140), 0.15 + i * 0.55, 0.3)
    return room(x, 1.2, 0.35, 3000)


def door():
    x = np.zeros(int(1.0 * SR))
    put(x, high(noise(0.05) * decay(0.05, 90), 900), 0.0, 0.6)
    put(x, knock(75, 1.3), 0.35)
    for i, f in enumerate((1660, 2490)):   # the shop bell
        put(x, np.sin(2 * np.pi * f * t(0.6)) * decay(0.6, 7), 0.08 + i * 0.09, 0.22)
    return room(x, 1.2, 0.3)


def splash():
    d = 2.2
    x = band(noise(d), 300, 3800, 1) * decay(d, 4.5, 0.015) * 1.6 + np.sin(2 * np.pi * (85 * t(d) - 9 * t(d) ** 2)) * decay(d, 9) * 1.4
    for _ in range(40):
        f, g = rng.uniform(300, 1100), rng.uniform(0.05, 0.12)
        put(x, np.sin(2 * np.pi * (f * t(g) + f * 3 * t(g) ** 2)) * np.hanning(int(g * SR)), 0.15 + rng.exponential(0.45) % 1.8, 0.3)
    return room(x, 1.5, 0.3)


def clink():
    x = sum(np.sin(2 * np.pi * f * t(0.9)) * decay(0.9, r, 0.001) * g for f, r, g in ((1830, 7, 1), (2960, 10, 0.7), (4370, 14, 0.5), (6120, 20, 0.3)))
    return room(x, 1.2, 0.3, 8000)


def stitch():
    """The needle goes in, then the thread is pulled all the way through."""
    x = np.zeros(int(0.75 * SR))
    put(x, low(noise(0.06), 1400) * decay(0.06, 70) * 2 + np.sin(2 * np.pi * 180 * t(0.06)) * decay(0.06, 50), 0.0)
    d = 0.55
    grain = (rng.random(int(d * SR)) < (90 + 260 * t(d) / d) / SR) * rng.uniform(0.5, 1, int(d * SR))
    pull = band(grain, 1400, 4600) * 7 + band(noise(d), 2000, 5200) * 0.14
    put(x, pull * np.sin(np.pi * (t(d) / d) ** 1.5) ** 0.8, 0.13)
    return room(x, 0.9, 0.25, 7000)


def crack():
    """Porcelain giving way."""
    x = np.zeros(int(1.0 * SR))
    for at in np.concatenate([[0, 0.018, 0.05], np.sort(rng.exponential(0.16, 22)) + 0.07]):
        f = rng.uniform(1800, 5200)
        if at < 0.9:
            put(x, high(noise(0.05), 1100) * decay(0.05, 110, 0.0005) + np.sin(2 * np.pi * f * t(0.05)) * decay(0.05, 80) * 0.5, at, rng.uniform(0.3, 0.7) if at > 0.06 else 1.3)
    return room(x, 1.3, 0.28, 8000)


def snap():
    """One stitch bursting."""
    f = np.cumsum(2 * np.pi * (190 + 260 * np.exp(-t(0.5) * 30)) / SR)
    x = sum(np.sin(k * f) / k for k in range(1, 8)) * decay(0.5, 13, 0.001) * 0.7
    put(x, high(noise(0.02), 1500) * decay(0.02, 200, 0.0003), 0, 1.5)
    return room(x, 1.0, 0.25)


def rubber():
    """Many balloons squeezed against glass."""
    d, x = 2.2, np.zeros(int(2.2 * SR))
    for _ in range(11):
        g, f = rng.uniform(0.25, 0.6), rng.uniform(260, 700)
        ph = np.cumsum(2 * np.pi * (f * (1 + 0.5 * (t(g) / g) ** 2)) * (1 + 0.05 * np.sin(2 * np.pi * rng.uniform(25, 50) * t(g))) / SR)
        put(x, band(np.sign(np.sin(ph)) * 0.5 + np.sin(ph), 300, 2600) * np.hanning(int(g * SR)), rng.uniform(0, d - g), rng.uniform(0.4, 1))
    return room(x, 1.0, 0.3, 4000)


def bell():
    """A church bell, a little flat."""
    d = 4.5
    x = sum(np.sin(2 * np.pi * 196 * m * t(d)) * decay(d, r, 0.003) * g for m, r, g in
            ((0.5, 0.5, 0.7), (1, 0.8, 1), (1.19, 1.0, 0.8), (1.5, 1.4, 0.4), (2, 1.6, 0.7), (2.52, 2.4, 0.35), (3.01, 3, 0.25), (4.1, 5, 0.15)))
    return room(x, 3, 0.35, 4000)


def breath():
    d = 1.5
    env = np.sin(np.pi * np.clip(t(d) / 0.6, 0, 1)) + 0.8 * np.sin(np.pi * np.clip((t(d) - 0.7) / 0.8, 0, 1))
    return room(sum(band(noise(d), f * 0.85, f * 1.15) * g for f, g in ((700, 1), (1500, 0.7), (2800, 0.4))) * env, 1.2, 0.3)


# --- whispers from the voices -------------------------------------------------------------------------
def clip(name):
    with wave.open(str(next(CLIPS.glob(name)))) as w:
        assert (w.getframerate(), w.getnchannels()) == (SR, 1)
        return np.frombuffer(w.readframes(w.getnframes()), np.int16) / 32768


def whispered(x, size=1024, hop=256):
    """The same words without the voice: its spectrum's outline, filled with noise."""
    x = np.concatenate([np.zeros(size), x, np.zeros(size)])
    win, out = np.hanning(size), np.zeros(len(x) + size)
    smooth = np.hanning(9) / np.hanning(9).sum()
    for a in range(0, len(x) - size, hop):
        mag = np.convolve(np.abs(np.fft.rfft(x[a:a + size] * win)), smooth, "same")
        out[a:a + size] += np.fft.irfft(mag * np.exp(1j * rng.uniform(0, 6.283, len(mag)))) * win
    return high(unit(out), 350)


def lies():
    """Everything this town ever lied about, closing in from both sides for 4.4 s."""
    d = 4.4
    out = np.zeros((int((d + 2.5) * SR), 2))
    names = ["10-*.wav", "14-*.wav", "15-*.wav", "34-*.wav", "42-*.wav", "39-*.wav"]
    for i in range(26):
        w = whispered(clip(names[i % len(names)])) if i < 12 else unit(clip(names[i % len(names)])) * 0.28
        k = rng.uniform(0.85, 1.15)
        w = np.interp(np.arange(0, len(w), k), np.arange(len(w)), w)
        at, pan = max(0, d * (i / 26) ** 0.7 - 0.3), rng.uniform(0.1, 0.9)
        put(out, room(w, 1.6, 0.4) * [1 - pan, pan], at, 0.25 + 0.75 * at / d)
    out[int(d * SR):] *= np.exp(-np.arange(len(out) - int(d * SR)) / SR * 7)[:, None]
    return out


def whisper_hold():
    """Juno's "Hold still", up close: mostly breath, with enough of her voice left to understand it."""
    x = clip("75-*.wav")[:int(0.68 * SR)]   # without "Dad"
    x[-4000:] *= np.linspace(1, 0, 4000)
    both = unit(x) * 0.75 + whispered(x)[1024:1024 + len(x)] * 0.45
    return room(np.interp(np.arange(0, len(x), 0.93), np.arange(len(x)), both), 1.8, 0.2, 7000)


MAKE = [amb_night, amb_storm, amb_shop, amb_river, amb_dread, hit, riser, sting, swell, thunder, creak, steps, door, splash, clink,
        stitch, crack, snap, rubber, bell, breath, lies, whisper_hold]

if __name__ == "__main__":
    DIR.mkdir(parents=True, exist_ok=True)
    for make in [m for m in MAKE if m.__name__ in sys.argv[1:]] or MAKE:
        x = make()
        x = x / np.abs(x).max() * 0.7   # equal peaks, like sounds.py; mix.py sets the real levels
        assert x.ndim == 2 and np.isfinite(x).all(), make.__name__
        with wave.open(str(DIR / f"{make.__name__}.wav"), "wb") as w:
            w.setparams((2, 2, SR, 0, "NONE", ""))
            w.writeframes((x * 32767).astype("<i2").tobytes())
        print(f"{make.__name__:13}{len(x) / SR:6.2f}s  average {20 * np.log10(np.sqrt((x ** 2).mean())):.0f} dB")
