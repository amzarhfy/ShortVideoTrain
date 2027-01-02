"""Episode 101's own sounds, in stereo: soft, warm and a little funny. Synthesised, so nothing needs a licence.

    VOICESTUDIO_PY src/audio/sounds101.py        -> renders/audio/sounds/*.wav (needs numpy and scipy; run it before mix.py;
                                                 names after it make only those)
"""
import sys
import wave

import numpy as np

import sounds005
from sounds005 import DIR, SR, band, decay, drift, high, loop, low, noise, put, room, t, unit

TONIC = 60       # every sound with a pitch is made of these notes, so that nothing fights the music
SCALE = (0, 2, 4, 7, 9)
LOOP = 24        # seconds of every atmosphere
rng = None       # a new one for every sound, so that making one alone gives the same file


def hz(step, octave=0):
    """A note of the scale: 0 is the tonic, 3 the fifth, 5 the tonic an octave up."""
    return 440 * 2 ** ((TONIC + 12 * (octave + step // 5) + SCALE[step % 5] - 69) / 12)


def sine(f, secs): return np.sin(2 * np.pi * f * t(secs))
def glide(f): return np.sin(np.cumsum(2 * np.pi * f / SR))
def hump(secs, p=1.0): return np.sin(np.pi * t(secs) / secs) ** p
def empty(secs): return np.zeros(int(secs * SR))
def pan(x, where): return np.stack([x * (1 - where), x * where], 1) * 1.4


def kalimba(f, secs=1.2, rate=5.0):
    """A warm plucked tine: most of what is musical here is played on it."""
    return (sine(f, secs) * decay(secs, rate, 0.003) + 0.28 * sine(2 * f, secs) * decay(secs, rate * 1.8, 0.003)
            + 0.10 * sine(5.4 * f, secs) * decay(secs, 45, 0.002) + 0.25 * low(noise(secs), 900) * decay(secs, 120))


def marimba(f, secs=0.7):
    return sine(f, secs) * decay(secs, 9, 0.003) + 0.35 * sine(3.9 * f, secs) * decay(secs, 30, 0.002) + 0.3 * low(noise(secs), 700) * decay(secs, 90)


def thud(f, body=1.0):
    """Something lands. The overtones and the breath of air are what a phone speaker can play."""
    d = 0.22
    return (sum(sine(f * m, d) * g for m, g in ((1, 0.8), (2.1, 0.7), (3.3, 0.45))) * decay(d, 27) + band(noise(d), 220, 1500, 1) * decay(d, 42) * 1.5) * body


def tune(notes, secs, voice=kalimba):
    """notes = (when, step, octave, gain)"""
    x = empty(secs)
    for at, step, octave, g in notes:
        put(x, voice(hz(step, octave)), at, g)
    return x


def sweep(secs, f0, f1, p=1.0):
    """Air moving from one pitch to another."""
    where, x, n = t(secs) / secs * 5, empty(secs), noise(secs)
    for i, f in enumerate(np.geomspace(f0, f1, 6)):
        x += band(n, f * 0.75, f * 1.3) * np.exp(-((where - i) ** 2))
    return x * hump(secs, p)


def scatter(x, make, count, first, last, lo=0.3, hi=1.0, spread=1.0):
    """Many small ones at random moments; spread over 1 puts more of them early."""
    for _ in range(count):
        put(x, make(), first + (last - first) * rng.random() ** spread, rng.uniform(lo, hi))
    return x


def both(side): return np.stack([side(), side()], 1)


# --- atmospheres: loops -------------------------------------------------------------------------------
def drop_glass():
    f = rng.uniform(1100, 2900)
    return sine(f, 0.03) * decay(0.03, 210) + low(noise(0.03), 2500) * decay(0.03, 300) * 0.5


def drop_water(lo=450, hi=1300):
    d, f = rng.uniform(0.03, 0.07), rng.uniform(lo, hi)
    return np.sin(2 * np.pi * (f * t(d) + f * 4 * t(d) ** 2)) * np.hanning(int(d * SR))


def air(lo, hi, gain=1.0):
    """Even noise that repeats after LOOP seconds."""
    return loop(both(lambda: band(noise(LOOP + 1.5), lo, hi, 1))) * gain


def slow(every, lo, hi): return np.stack([drift(LOOP, every, lo, hi) for _ in range(2)], 1)


def drops(make, count, gain):
    out = np.zeros((int((LOOP + 1.5) * SR), 2))
    for _ in range(count):
        put(out, pan(make(), rng.uniform(0.15, 0.85)), rng.uniform(0, LOOP + 1.3), rng.uniform(0.2, 1) * gain)
    return loop(out)


def amb_rain_window():
    """Rain on the glass of a small warm room."""
    return air(250, 2200, 0.16) * slow(3, 0.6, 1) + air(120, 420, 0.25) + drops(drop_glass, 1500, 0.32)


def amb_rain_street():
    """Rain on stone, puddles and a gutter."""
    return air(350, 4200, 0.22) * slow(4, 0.7, 1) + air(90, 260, 0.35) * slow(5, 0.4, 1) + drops(drop_water, 700, 0.30) + drops(drop_glass, 500, 0.15)


def sea(every=6.0, strength=1.0):
    """Waves that roll in, fold over and draw back."""
    out = air(90, 300, 0.35) * slow(5, 0.6, 1)
    for side in range(2):
        x = (t(LOOP) / every + side * 0.06) % 1
        rise, fall = np.clip(x / 0.45, 0, 1), np.clip((1 - x) / 0.55, 0, 1)
        swell = np.sin(np.pi / 2 * rise) ** 3 * np.sin(np.pi / 2 * fall) ** 1.5
        foam = np.clip((x - 0.33) / 0.14, 0, 1) ** 2 * fall ** 2.5
        size = drift(LOOP, every, 0.6, 1)
        out[:, side] += (air(160, 900)[:, side] * swell * 0.75 + air(900, 4200)[:, side] * foam * 0.32) * size * strength
    return out


def amb_sea():
    return sea()


def amb_sea_evening():
    """The same sea from a porch at night: crickets, and a shell chime that stirs now and then."""
    out = sea(8.0, 0.8)
    for where, f, every in ((0.2, 3900, 0.9), (0.8, 4250, 1.1)):
        beat = LOOP / round(LOOP / every)
        x = t(LOOP)
        chirp = np.clip(np.sin(2 * np.pi * 27 * x), 0, 1) * (np.sin(np.pi * np.clip((x % beat) / 0.32, 0, 1)) ** 2) * drift(LOOP, 4, 0.2, 1)
        out += pan(np.sin(2 * np.pi * f * x) * chirp * 0.022, where)
    chime = np.zeros((int((LOOP + 1.5) * SR), 2))
    for at in (3.1, 3.5, 4.2, 11.8, 12.1, 18.6, 19.3, 19.5):
        put(chime, pan(sine(hz(int(rng.integers(5, 10)), 1), 1.4) * decay(1.4, 4), rng.uniform(0.3, 0.7)), at, 0.035)
    return out + loop(chime)


def amb_cosy():
    """A small room with soft things in it, and a clock somewhere."""
    out = air(140, 700, 0.2) * slow(6, 0.7, 1)
    for i in range(LOOP):
        put(out, pan(marimba(520 if i % 2 else 430, 0.12), 0.62), i + 0.2, 0.05)
    return out


def scribble(secs):
    """A pen on paper: short strokes."""
    x, at = empty(secs), 0.0
    while at < secs - 0.2:
        d = rng.uniform(0.05, 0.16)
        put(x, band(noise(d), 1300, 4300, 1) * hump(d, 0.7), at, rng.uniform(0.4, 1))
        at += d + rng.choice((0.01, 0.03, 0.14))
    return x


def amb_hall():
    """An exam: a large cold room, twenty pens and a clock."""
    x = empty(LOOP + 1.5)
    for _ in range(7):
        x += scribble(LOOP + 1.5) * rng.uniform(0.03, 0.08)
    wet = room(x, 1.6, 0.45, 3500)[:int((LOOP + 1.5) * SR)]
    out = loop(wet) + air(100, 500, 0.16)
    for i in range(LOOP):
        put(out, pan(thud(330, 0.5), 0.5), i + 0.1, 0.10)
    return out


def amb_kitchen():
    """Sun, a pot of soup and birds outside."""
    def bird():
        d = rng.uniform(0.07, 0.15)
        f = rng.uniform(2300, 3300)
        return glide(f * (1 + 0.18 * np.sin(np.pi * t(d) / d * rng.choice((1, 2))))) * hump(d)
    out = air(140, 1500, 0.16) + drops(lambda: drop_water(170, 420), 420, 0.30)
    song = np.zeros((int((LOOP + 1.5) * SR), 2))
    for at in (1.0, 5.2, 9.9, 14.1, 20.4):
        for i in range(int(rng.integers(3, 6))):
            put(song, pan(bird(), 0.75), at + i * 0.19, 0.11)
    return out + loop(song)


def amb_both():
    """Two homes, one wall: her rain on the left, his sea on the right."""
    return amb_rain_window() * [1.25, 0.22] + sea(8.0) * [0.18, 1.1]


def walla(secs, people, pitch=(110, 260), lively=1.0):
    """People talking happily with no real words, as seen from across the street."""
    out = np.zeros((int(secs * SR), 2))
    for _ in range(people):
        f0 = rng.uniform(*pitch)
        ph = np.cumsum(f0 * (1 + 0.14 * lively * (drift(secs, 0.35, -1, 1))) / SR)
        say, at = empty(secs), rng.uniform(0, 1)
        while at < secs - 0.4:
            d = rng.uniform(0.10, 0.24)
            put(say, np.hanning(int(d * SR)), at, rng.uniform(0.4, 1))
            at += d * 0.9 + rng.choice((0.0, 0.02, 0.05, 0.6))
        voice, vowel = 2 * (ph % 1) - 1, drift(secs, 0.3, 0, 1)
        x = band(voice, 330, 620) * (1 - vowel) + band(voice, 620, 1150) * vowel + 0.25 * band(voice, 1500, 2300)
        out += pan(x * say, rng.uniform(0.1, 0.9)) * rng.uniform(0.4, 1)
    return low(out.T, 2400).T


def amb_party():
    """New Year's Eve in the street."""
    return loop(walla(LOOP + 1.5, 16)) * 0.5 + air(150, 900, 0.10)


def burst(size=1.0, dark=2200):
    """One firework opening: a round boom, then air, then sparks."""
    d = 2.4
    fall = np.cumsum(2 * np.pi * (70 + 100 * np.exp(-t(d) * 14)) / SR)
    x = high(np.tanh(1.5 * (np.sin(fall) + 0.7 * np.sin(2 * fall) + 0.5 * np.sin(3 * fall))), 90) * decay(d, 5.5, 0.004) * size * 0.7
    return x + band(noise(d), 160, dark, 1) * decay(d, 6, 0.004) * 1.5 + band(noise(d), 250, 1100) * decay(d, 2.6, 0.03) * 0.9


def spark():
    f = rng.uniform(1500, 3800)
    return band(noise(0.03), f * 0.7, f * 1.3) * decay(0.03, 170, 0.0006) * 2.2


def amb_fireworks():
    """A whole town celebrating a few streets away."""
    out = np.zeros((int((LOOP + 1.5) * SR), 2))
    for _ in range(34):
        where, at = rng.uniform(0.1, 0.9), rng.uniform(0, LOOP - 1)
        put(out, pan(low(burst(), 620), where), at, rng.uniform(0.25, 0.8))
        put(out, pan(low(scatter(empty(1.4), spark, 50, 0, 1.3), 2600), where), at + 0.25, rng.uniform(0.1, 0.4))
    return loop(out) + air(90, 400, 0.10)


# --- the phone ----------------------------------------------------------------------------------------
def tap(f=None):
    f = f or rng.uniform(620, 820)
    return sine(f, 0.08) * decay(0.08, 75, 0.0015) + low(noise(0.08), 1900) * decay(0.08, 130) * 0.9


def type_slow():
    """One finger."""
    x = empty(1.3)
    for i, at in enumerate((0, 0.27, 0.49, 0.80, 0.98)):
        put(x, tap(), at, 0.7 + 0.3 * (i % 2))
    return x


def typing():
    x, at = empty(1.4), 0.0
    while at < 1.25:
        put(x, tap(), at, rng.uniform(0.5, 1))
        at += rng.uniform(0.06, 0.14)
    return x


def deleting():
    """The same letters, taken back."""
    x = empty(1.1)
    for i in range(12):
        put(x, tap(780 * 0.95 ** i), i * 0.08, 0.9 - 0.03 * i)
    return x


def send():
    x = sweep(0.38, 500, 3200) * 0.9
    put(x, glide(hz(3) * 2 ** (t(0.3) / 0.3 * 5 / 12)) * hump(0.3), 0.02, 0.16)
    return x


def gull_small():
    """The little white gull of the app says hello."""
    x = empty(0.55)
    for at, f, d in ((0, 1150, 0.13), (0.17, 1300, 0.24)):
        c = f * (1 + 0.28 * np.sin(np.pi * (t(d) / d) ** 0.7)) * (1 - 0.15 * t(d) / d)
        put(x, low(glide(c) + 0.4 * glide(2 * c) + 0.2 * glide(3 * c), 3600) * hump(d, 0.7), at)
    return x


def gullmail():
    """The app's own sound, which comes back through the whole film: two warm notes going up, and a hint of a gull."""
    x = tune([(0, 3, 0, 0.8), (0.13, 5, 0, 1.0), (0.13, 5, 1, 0.25)], 1.6)
    put(x, low(gull_small(), 2400), 0.2, 0.07)
    return x


def buzz():
    """A phone humming on wood."""
    x = empty(0.95)
    for at in (0, 0.45):
        hum = sum(sine(156 * k, 0.34) / k ** 1.3 for k in range(1, 7)) * (0.75 + 0.25 * sine(31, 0.34))
        put(x, low(hum, 850) * hump(0.34, 0.35), at)
    return x


def ring():
    """A marimba ringtone, played twice."""
    notes = [(a + i * 0.15, s, 1, g) for a in (0, 0.85) for i, (s, g) in enumerate(((0, 0.8), (2, 0.7), (3, 0.8), (5, 1)))]
    return tune(notes, 2.2, marimba)


def connect():
    """The call is answered."""
    return tune([(0, 2, 0, 0.7), (0.11, 3, 0, 0.8), (0.22, 5, 0, 1)], 1.4)


def voicenote():
    x = tune([(0, 0, 1, 0.8), (0.09, 3, 1, 0.9)], 0.9, marimba)
    put(x, sweep(0.5, 400, 1500) * 0.3, 0.05)
    return x


def swipe():
    x = sweep(0.2, 900, 3000) * 0.9
    put(x, tap(950), 0.10, 0.45)
    return x


def swipe_stop():
    """All those pictures stop dead."""
    x = sweep(0.18, 2600, 500) * 0.8
    x = np.append(x, empty(0.3))
    put(x, thud(210), 0.15, 1.1)
    return x


def potato():
    """The potato's own two notes, low and round, with a wobble."""
    def note(f):
        d = 0.55
        return (glide(f * (1 + 0.05 * np.exp(-t(d) * 9) * np.sin(2 * np.pi * 9 * t(d)))) + 0.4 * sine(2 * f, d)) * decay(d, 6.5, 0.006) + 0.5 * low(noise(d), 600) * decay(d, 60)
    x = empty(1.0)
    put(x, note(hz(3, -1)), 0, 0.9)
    put(x, note(hz(0, -1)), 0.2, 1)
    return x


def photo_load():
    """A picture that comes down line by line."""
    return tune([(i * 0.17, i, 0, 0.45 + 0.09 * i) for i in range(6)], 1.9, marimba)


def phone_slide():
    """Across the floor, and it stops against a shoe."""
    d = 0.75
    x = band(noise(d), 300, 1900, 1) * np.linspace(1, 0.35, int(d * SR)) ** 1.5 * (0.7 + 0.3 * drift(d, 0.05, 0, 1)) * np.minimum(1, t(d) / 0.03)
    x = np.append(x, empty(0.25))
    put(x, thud(160), d - 0.02, 0.9)
    return x


# --- paper, pens, books -------------------------------------------------------------------------------
def pen():
    return scribble(1.5)


def pen_down():
    x = empty(0.35)
    put(x, marimba(880, 0.2), 0, 0.9)
    put(x, marimba(1040, 0.15), 0.09, 0.35)
    return x


def page():
    d = 0.34
    return band(noise(d), 700, 4600, 1) * hump(d, 1.4) * (0.55 + 0.45 * drift(d, 0.03, 0, 1)) + 0.25 * sweep(d, 500, 2400)


def pages():
    """A calendar losing its days."""
    x, at = empty(1.9), 0.0
    while at < 1.5:
        put(x, page(), at, rng.uniform(0.5, 1))
        at += rng.uniform(0.09, 0.15)
    return x


def book_slam():
    x = thud(105, 1.2)
    return np.append(x + band(noise(0.22), 300, 1800) * decay(0.22, 40) * 0.9, empty(0.15))


def books_fall():
    """A whole desk, swept clean."""
    x = empty(1.5)
    put(x, sweep(0.45, 400, 1600), 0, 0.5)
    for at in np.sort(rng.uniform(0.25, 1.05, 9)):
        put(x, thud(rng.uniform(85, 190)), at, rng.uniform(0.4, 1))
    put(x, page(), 0.9, 0.5)
    return x


def dominoes():
    """A row of books goes down, faster and faster, and the last one lands."""
    x, at, step = empty(2.1), 0.0, 0.17
    for i in range(14):
        put(x, thud(190 + 14 * i, 0.9) + np.append(marimba(430 + 24 * i, 0.15) * 0.35, empty(0.07)), at, 0.6 + 0.02 * i)
        at, step = at + step, step * 0.93
    put(x, thud(80, 1.3), at + 0.08, 1.1)
    return x


# --- people and their things --------------------------------------------------------------------------
def medal():
    """One more round a neck: ribbon, then metal on metal, not too bright."""
    x = empty(0.9)
    put(x, band(noise(0.2), 600, 2600, 1) * hump(0.2), 0, 0.35)
    for at, g in ((0.12, 1), (0.2, 0.45), (0.31, 0.2)):
        put(x, sum(sine(f, 0.55) * decay(0.55, r, 0.001) * k for f, r, k in ((1480, 9, 1), (2310, 13, 0.55), (3420, 20, 0.25))), at, g * 0.6)
    return x


def clap():
    return band(noise(0.06), 600, 2600, 1) * decay(0.06, rng.uniform(70, 110), 0.001)


def applause():
    """About fifteen polite people, and then they have somewhere else to be."""
    d, out = 2.8, np.zeros((int(3.0 * SR), 2))
    for _ in range(15):
        at, every, where = rng.uniform(0, 0.3), rng.uniform(0.19, 0.27), rng.uniform(0.1, 0.9)
        stop = rng.uniform(1.5, d)
        while at < stop:
            put(out, pan(clap(), where), at, rng.uniform(0.5, 1) * (1 - 0.5 * at / d))
            at += every * rng.uniform(0.93, 1.07)
    return out


def gasp_small():
    """A classroom draws in its breath."""
    out = np.zeros((int(0.85 * SR), 2))
    for _ in range(8):
        d, size = rng.uniform(0.35, 0.55), rng.uniform(0.9, 1.25)
        env = np.minimum(1, t(d) / 0.13) * np.clip(1 - t(d) / d, 0, 1) ** 1.5
        put(out, pan(sum(band(noise(d), f * size * 0.85, f * size * 1.15) * g for f, g in ((700, 1), (1300, 0.7), (2500, 0.3))) * env, rng.uniform(0.1, 0.9)), rng.uniform(0, 0.16), rng.uniform(0.5, 1))
    return out


def cheer():
    """The town, far off: one long happy vowel from many people."""
    d, out = 3.2, np.zeros((int(3.2 * SR), 2))
    for _ in range(26):
        f = rng.uniform(190, 420) * (1 + 0.22 * np.sin(np.pi * np.clip(t(d) / rng.uniform(1.6, 3), 0, 1)) + 0.02 * np.sin(2 * np.pi * rng.uniform(4, 6) * t(d)))
        voice = 2 * (np.cumsum(f / SR) % 1) - 1
        out += pan((band(voice, 420, 800) + 0.6 * band(voice, 900, 1500)) * np.clip(t(d) / rng.uniform(0.15, 0.6), 0, 1) * np.clip(1 - t(d) / rng.uniform(2, d), 0, 1), rng.uniform(0.1, 0.9))
    return low(out.T, 1900).T


def knuckles():
    x = empty(0.6)
    for at in (0, 0.09, 0.15, 0.33):
        put(x, marimba(rng.uniform(600, 900), 0.06) + high(noise(0.06), 900) * decay(0.06, 260) * 0.3, at, rng.uniform(0.5, 1))
    return x


def glasses():
    """Pushed back up a nose."""
    x = empty(0.25)
    put(x, tap(1500), 0, 0.5)
    put(x, tap(1150), 0.07, 0.8)
    return x


def rustle():
    d = 0.6
    return band(noise(d), 350, 2600, 1) * hump(d, 1.2) * (0.3 + 0.7 * drift(d, 0.05, 0, 1))


def sniff():
    d = 0.34
    return band(noise(d), 1100, 2900) * np.clip(t(d) / d, 0, 1) ** 1.3 * np.minimum(1, (d - t(d)) / 0.05)


def springs():
    """She lands on the bed, and bounces twice more."""
    x = empty(1.5)
    for at, g in ((0, 1), (0.42, 0.6), (0.74, 0.35)):
        put(x, thud(75, 1.1), at, g)
        d = 0.45
        boing = glide(300 + 150 * np.sin(2 * np.pi * 13 * t(d)) * np.exp(-t(d) * 5)) + 0.5 * glide(470 + 190 * np.sin(2 * np.pi * 11 * t(d)) * np.exp(-t(d) * 5))
        put(x, low(boing, 2200) * decay(d, 9, 0.01), at + 0.03, g * 0.32)
    return x


def flop():
    """Somebody sits down against a wall, or falls into a pillow."""
    d = 0.4
    return glide(72 + 50 * np.exp(-t(d) * 25)) * decay(d, 15, 0.005) * 0.5 + band(noise(d), 130, 900, 1) * decay(d, 15, 0.01) * 2


def tumble():
    """Off the bed, blanket and all."""
    x = empty(1.0)
    put(x, rustle(), 0, 0.7)
    put(x, flop() * 1.1, 0.38)
    put(x, thud(120), 0.55, 0.5)
    put(x, thud(150), 0.66, 0.25)
    return x


def chair_fall():
    x = empty(0.95)
    d = 0.24
    put(x, band(noise(d), 260, 900) * hump(d) * (0.6 + 0.4 * sine(48, d)), 0, 0.8)
    for at, f, g in ((0.27, 120, 1), (0.38, 210, 0.55), (0.49, 165, 0.3)):
        put(x, thud(f), at, g)
    return x


def lamp_fall():
    x = empty(1.2)
    for at, g in ((0, 1), (0.16, 0.5), (0.27, 0.25)):
        put(x, thud(200), at, g * 0.8)
        put(x, sum(sine(f, 0.5) * decay(0.5, r) * k for f, r, k in ((690, 9, 1), (1130, 12, 0.6), (1870, 18, 0.3))), at, g * 0.35)
    return x


def bonk():
    """A lamp post, met head on. Friendly."""
    d = 1.5
    return sum(sine(f, d) * decay(d, r, 0.002) * g for f, r, g in ((247, 4, 1), (392, 5, 0.55), (663, 7, 0.4), (1040, 11, 0.2))) + low(noise(d), 700) * decay(d, 50) * 1.2


# --- kitchen ------------------------------------------------------------------------------------------
def bowl(f=None):
    f = f or rng.uniform(950, 1900)
    return sine(f, 0.5) * decay(0.5, 11, 0.001) + 0.5 * sine(f * 2.43, 0.5) * decay(0.5, 19, 0.001) + 0.15 * sine(f * 4.1, 0.5) * decay(0.5, 40, 0.001)


def spoons():
    """Three people and their soup."""
    out = np.zeros((int(2.2 * SR), 2))
    for at in np.sort(rng.uniform(0, 1.65, 13)):
        put(out, pan(bowl(), rng.choice((0.2, 0.5, 0.8))), at, rng.uniform(0.3, 1))
    return out


def family():
    """All three at once, until somebody says something."""
    return walla(1.85, 3, (115, 230))


def spoon_stop():
    """The last one, and nobody moves."""
    return sum(sine(f, 1.8) * decay(1.8, r, 0.001) * g for f, r, g in ((1180, 3.2, 1), (2870, 6, 0.4), (4700, 12, 0.12)))


def slurp():
    d = 0.9
    x = sweep(d, 420, 1900, 0.6) * (0.55 + 0.45 * np.sin(2 * np.pi * np.cumsum(20 + 16 * t(d) / d) / SR))
    x = np.append(x, empty(0.2))
    put(x, np.sin(2 * np.pi * (380 * t(0.06) + 4200 * t(0.06) ** 2)) * np.hanning(int(0.06 * SR)), d - 0.03, 0.9)
    return x


def steam():
    """Two lenses go white."""
    d = 1.0
    return band(noise(d), 1400, 4200, 1) * np.minimum(1, t(d) / 0.12) * np.exp(-t(d) * 3.5)


def snip_small():
    """Ordinary little scissors, twice."""
    x = empty(0.75)
    for at in (0, 0.33):
        put(x, sweep(0.12, 1400, 3400), at, 0.5)
        put(x, band(noise(0.05), 1300, 4200, 1) * decay(0.05, 150, 0.002) * 0.3 + marimba(1900, 0.05) * 0.3, at + 0.11, 0.9)
    return x


# --- money --------------------------------------------------------------------------------------------
def coin_ring(f=None, secs=0.45):
    f = f or rng.uniform(2100, 2700)
    return sum(sine(f * m, secs) * decay(secs, r, 0.001) * g for m, r, g in ((1, 10, 1), (1.52, 15, 0.5), (2.1, 24, 0.2)))


def coin_jar():
    """One coin into a glass jar."""
    x = empty(0.8)
    for at, g in ((0, 1), (0.11, 0.5), (0.18, 0.25)):
        put(x, coin_ring() * 0.6 + bowl(1350)[:int(0.45 * SR)] * 0.6, at, g)
    return x


def coins_jar():
    """Saving up: one after the other, a little fuller each time."""
    x = empty(2.1)
    for i in range(8):
        put(x, coin_ring(2000 + 90 * i) * 0.6 + bowl(1150 + 60 * i)[:int(0.45 * SR)] * 0.6, i * 0.2 + rng.uniform(-0.02, 0.02) + 0.02, rng.uniform(0.6, 1))
    return x


def piggy():
    """A china pig gives up everything it has."""
    x = empty(1.3)
    put(x, thud(140, 1.1), 0)
    for at in np.append([0, 0.012, 0.03], rng.exponential(0.11, 22) + 0.03):
        if at < 1.0:
            put(x, bowl(rng.uniform(900, 2600))[:int(0.2 * SR)] * decay(0.2, 14) + high(noise(0.2), 900) * decay(0.2, 90, 0.0008) * 0.35, at, rng.uniform(0.25, 0.7))
    return x


def coins_roll():
    """Three coins, and that is all there was."""
    x = empty(2.3)
    for at, secs, f in ((0, 1.1, 2050), (0.35, 1.3, 2300), (0.6, 1.6, 1850)):
        spin = np.cumsum(7 + 26 * (t(secs) / secs) ** 3) / SR
        put(x, (sine(f, secs) + 0.4 * sine(f * 1.52, secs)) * (0.5 + 0.5 * np.cos(2 * np.pi * spin)) ** 3 * (1 - t(secs) / secs) ** 0.7 * np.minimum(1, t(secs) / 0.01), at, 0.5)
        put(x, coin_ring(f), at, 0.7)
    return x


# --- doors, lights, clocks ----------------------------------------------------------------------------
def door_soft():
    """An inside door, opened by somebody who hoped it wouldn't creak."""
    d = 0.95
    rate = 34 + 30 * np.sin(np.pi * t(d) / d) + drift(d, 0.1, -6, 6)
    pulse = (np.diff(np.floor(np.cumsum(rate / SR)), prepend=0) > 0) * rng.uniform(0.4, 1, int(d * SR))
    x = np.append(unit(sum(band(pulse, f * 0.94, f * 1.06) * g for f, g in ((390, 1), (720, 0.7), (1180, 0.35)))) * hump(d, 0.7), empty(0.1))
    return np.append(thud(300, 0.5), x[int(0.12 * SR):])


def door_burst():
    """The roof door flies open."""
    x = empty(1.0)
    put(x, tap(500), 0, 0.8)
    put(x, sweep(0.3, 300, 1500), 0.04, 0.8)
    put(x, thud(88, 1.3), 0.28)
    put(x, sum(sine(f, 0.6) * decay(0.6, 9) for f in (196, 311, 523)) * 0.16, 0.28)
    return x


def light_switch():
    x = empty(0.2)
    put(x, tap(1250), 0, 0.7)
    put(x, tap(840), 0.035, 1)
    return x


def tick(f, where): return pan(np.append(marimba(f, 0.16) + high(noise(0.16), 1200) * decay(0.16, 320) * 0.25, empty(0.05)), where)
def tick_left(): return tick(690, 0.12)      # her clock
def tick_right(): return tick(560, 0.88)     # his


def clock_spin():
    """Three hours in two seconds."""
    d, x, at = 2.0, empty(2.1), 0.0
    while at < d - 0.05:
        put(x, marimba(600 if int(at * 50) % 2 else 510, 0.08), at, 0.7)
        at += 0.03 + 0.11 * abs(2 * at / d - 1) ** 1.5
    return x + np.append(sweep(d, 300, 900) * 0.3, empty(0.1))


def chimes():
    """Twelve, over and over as soft as the first."""
    out = np.zeros((int(9.4 * SR), 2))
    for i in range(12):
        f, d = hz(0, 0), 2.6
        x = sum(sine(f * m, d) * decay(d, r, 0.006) * g for m, r, g in ((0.5, 2, 0.45), (1, 2.6, 1), (2, 3.6, 0.4), (3, 5, 0.16), (4.2, 8, 0.07)))
        put(out, pan(x, 0.38 if i % 2 else 0.62), i * 0.58, 1 - 0.035 * i)
    return out


# --- feet ---------------------------------------------------------------------------------------------
def feet(step, every, count, tail=0.3):
    x = empty(every * count + tail)
    for i in range(count):
        put(x, step(i), i * every + rng.uniform(0, 0.012), 1 if i % 2 else 0.82)
    return x


def wet_step(i=0):
    x = np.append(thud(120 + 15 * (i % 2), 0.6), empty(0.08))
    put(x, band(noise(0.24), 600, 3000, 1) * decay(0.24, 19, 0.012), 0.01, 0.6)
    return scatter(x, drop_water, 4, 0.05, 0.22, 0.1, 0.3)


def run_wet(): return feet(wet_step, 0.29, 6)
def run_wood(): return feet(lambda i: thud(115 + 22 * (i % 2)) + np.append(marimba(330, 0.12) * 0.25, empty(0.10)), 0.25, 6)
def run_sand(): return feet(lambda i: band(noise(0.2), 250, 2000, 1) * hump(0.2, 0.8) * (0.5 + 0.5 * drift(0.2, 0.02, 0, 1)) + np.append(low(noise(0.1), 200) * decay(0.1, 30) * 2, empty(0.1)), 0.29, 6)
def tiptoe(): return feet(lambda i: thud(170 + 30 * (i % 2), 0.5), 0.42, 4)
def steps_soft(): return feet(lambda i: thud(100 + 12 * (i % 2), 0.8), 0.46, 4)


def puddle():
    """One happy foot in a puddle."""
    x = np.append(wet_step(1), empty(0.35))
    put(x, band(noise(0.4), 450, 2600, 1) * decay(0.4, 10, 0.02), 0, 0.6)
    return scatter(x, drop_water, 14, 0.08, 0.5, 0.15, 0.5, 1.6)


# --- street and sea -----------------------------------------------------------------------------------
def bus():
    """It comes, it does not stop, it goes: left to right, over wet stone."""
    d = 3.0
    near = np.exp(-((t(d) - 1.35) / 0.55) ** 2)
    f = 58 * (1.06 - 0.12 / (1 + np.exp(-(t(d) - 1.35) * 7)))
    engine = low(sum(np.sin(k * np.cumsum(2 * np.pi * f / SR)) / k for k in range(1, 9)), 700) * (0.8 + 0.2 * drift(d, 0.1, 0, 1))
    x = (high(engine, 110) * 1.1 + band(noise(d), 300, 2600, 1) * 0.9) * (near + 0.06) * np.minimum(1, np.minimum(t(d), d - t(d)) / 0.4)
    side = 1 / (1 + np.exp(-(t(d) - 1.35) * 4))
    return np.stack([x * (1 - 0.8 * side), x * (0.2 + 0.8 * side)], 1)


def bus_splash():
    """A whole puddle, over a whole girl."""
    d = 2.0
    x = band(noise(d), 260, 3000, 1) * decay(d, 5, 0.03) * 1.5 + low(noise(d), 350) * decay(d, 9, 0.02) * 1.6
    return scatter(x, drop_water, 60, 0.15, 1.85, 0.1, 0.45, 1.7)


def drips():
    """What is left of it, running off her hair."""
    x = empty(1.5)
    for at, f in ((0, 700), (0.3, 920), (0.52, 620), (0.95, 1010), (1.3, 760)):
        put(x, np.sin(2 * np.pi * (f * t(0.06) + f * 5 * t(0.06) ** 2)) * np.hanning(int(0.06 * SR)), at, 0.8)
    return x


def umbrella():
    """Fwoomp."""
    x = empty(0.6)
    put(x, sweep(0.22, 250, 1300), 0, 1)
    put(x, low(noise(0.3), 620) * decay(0.3, 17, 0.006) * 2 + np.append(thud(130), empty(0.08)), 0.17, 0.9)
    return x


def gulls():
    """Two of them, out over the water."""
    out = np.zeros((int(2.8 * SR), 2))
    for at, f, where, g in ((0, 980, 0.3, 1), (0.42, 1040, 0.3, 0.8), (0.8, 960, 0.3, 0.6), (1.25, 1180, 0.75, 0.45), (1.6, 1120, 0.75, 0.35)):
        d = 0.36
        c = f * (0.85 + 0.45 * np.sin(np.pi * (t(d) / d) ** 0.6))
        put(out, pan(low(glide(c) + 0.5 * glide(2 * c) + 0.3 * glide(3 * c), 2600) * hump(d, 0.8), where), at, g)
    return out


def big_wave():
    """Where a wall was, there is an ocean."""
    d = 4.0
    env = np.sin(np.pi / 2 * np.clip(t(d) / 1.5, 0, 1)) ** 2 * np.clip((d - t(d)) / 2.5, 0, 1) ** 1.5
    return both(lambda: (low(noise(d), 260) * 1.8 + band(noise(d), 200, 900) * 1.1 + band(noise(d), 900, 3200, 1) * 0.35 * np.clip(t(d) - 0.9, 0, 1)) * env)


def sparkler():
    d = 2.2
    x = high(noise(d), 1800) * 0.05 * hump(d, 0.4)
    return low(scatter(x, spark, 190, 0, d - 0.1, 0.2, 0.9) * hump(d, 0.3), 5200)


def party_horn():
    d = 0.7
    f = 330 * (1 + 0.05 * np.minimum(1, t(d) / 0.1)) * (1 + 0.012 * np.sin(2 * np.pi * 24 * t(d)))
    return low(2 * (np.cumsum(f / SR) % 1) - 1, 1700) * np.minimum(1, t(d) / 0.04) * np.minimum(1, (d - t(d)) / 0.12)


# --- fireworks ----------------------------------------------------------------------------------------
def fw_launch():
    """A thin line of light goes up, 0.8 s. The burst goes on its end."""
    d = 0.8
    f = 700 * 2 ** (1.1 * t(d) / d)
    x = (glide(f * (1 + 0.01 * np.sin(2 * np.pi * 17 * t(d)))) * 0.25 + band(noise(d), 600, 2600, 1) * 0.6) * (0.25 + 0.75 * t(d) / d) * np.minimum(1, (d - t(d)) / 0.06)
    return x * np.minimum(1, t(d) / 0.12)


def fw_burst():
    x = np.append(burst(1.2, 3000), empty(0.4))
    return room(scatter(x, spark, 130, 0.2, 2.4, 0.08, 0.35, 1.6), 2.0, 0.3, 3500)


def fw_crackle():
    """Gold rain: hundreds of tiny ones, thinning out."""
    out = np.zeros((int(2.4 * SR), 2))
    for _ in range(330):
        put(out, pan(spark(), rng.uniform(0.1, 0.9)), 2.2 * rng.random() ** 1.7, rng.uniform(0.15, 0.8))
    return low(out.T, 5500).T


def fw_far():
    x = low(burst(1.3, 1200), 700)
    return room(x, 2.4, 0.5, 1200)


# --- colour and feeling -------------------------------------------------------------------------------
def shimmer():
    """Colour comes back into his world: a soft chord that opens, and light falling through it."""
    d, out = 3.4, np.zeros((int(3.4 * SR), 2))
    for i, (s, o, g) in enumerate(((0, -1, 0.5), (3, -1, 0.45), (0, 0, 0.5), (2, 0, 0.4), (3, 0, 0.35), (1, 1, 0.2))):
        f = hz(s, o)
        pad = (sine(f * 0.998, d) + sine(f * 1.002, d) + 0.3 * sine(2 * f, d)) * hump(d, 1.3)
        out += pan(pad, 0.3 + 0.08 * i) * g * 0.3
    for i in range(15):
        put(out, pan(kalimba(hz(i % 10, 1), 1.0, 6), 0.2 + 0.6 * rng.random()), 0.25 + i * 0.13, 0.10 + 0.05 * np.sin(np.pi * i / 14))
    return out


def gliss_up(): return tune([(i * 0.045, i, 0, 0.5 + 0.05 * i) for i in range(11)], 1.5)
def gliss_down(): return tune([(i * 0.06, 9 - i, 0, 0.9 - 0.05 * i) for i in range(10)], 1.5)


MAKE = [amb_rain_window, amb_rain_street, amb_sea, amb_sea_evening, amb_cosy, amb_hall, amb_kitchen, amb_both, amb_party, amb_fireworks,
        tap, type_slow, typing, deleting, send, gull_small, gullmail, buzz, ring, connect, voicenote, swipe, swipe_stop, potato, photo_load, phone_slide,
        pen, pen_down, page, pages, book_slam, books_fall, dominoes, medal, applause, gasp_small, cheer, knuckles, glasses, rustle, sniff,
        springs, flop, tumble, chair_fall, lamp_fall, bonk, spoons, family, spoon_stop, slurp, steam, snip_small, coin_jar, coins_jar, piggy, coins_roll,
        door_soft, door_burst, light_switch, tick_left, tick_right, clock_spin, chimes, run_wet, run_wood, run_sand, tiptoe, steps_soft, puddle,
        bus, bus_splash, drips, umbrella, gulls, big_wave, sparkler, party_horn, fw_launch, fw_burst, fw_crackle, fw_far, shimmer, gliss_up, gliss_down]
assert not {m.__name__ for m in MAKE} & ({m.__name__ for m in sounds005.MAKE} | {"balloon", "snip", "whoosh", "gasp", "murmur", "heartbeat", "boom"}), "that name belongs to Parts 1 to 3"

if __name__ == "__main__":
    DIR.mkdir(parents=True, exist_ok=True)
    for make in MAKE:
        name = make.__name__
        if sys.argv[1:] and name not in sys.argv[1:]:
            continue
        rng = sounds005.rng = np.random.default_rng([101, *name.encode()])
        x = make()
        if name.startswith("amb_"):
            x = x[:LOOP * SR]
            jump = np.abs(x[0] - x[-1]).max() / (np.abs(np.diff(x, axis=0)).max() + 1e-9)
            assert len(x) == LOOP * SR and jump <= 1, f"{name}: you can hear where it repeats"
        else:
            if x.ndim == 1:
                x = room(x, 0.5, 0.14, 5000)
                x = x / x.std(0) * x.std()   # the room is random: put the sound back in the middle
            n = np.arange(len(x))
            x = x * np.minimum(1, np.minimum(n / (0.002 * SR), (len(x) - 1 - n) / (0.04 * SR)))[:, None]
        x = x / np.abs(x).max() * 0.7   # equal peaks, like sounds005.py; mix.py sets the real levels
        assert x.ndim == 2 and np.isfinite(x).all(), name
        with wave.open(str(DIR / f"{name}.wav"), "wb") as w:
            w.setparams((2, 2, SR, 0, "NONE", ""))
            w.writeframes((x * 32767).astype("<i2").tobytes())
        print(f"{name:16}{len(x) / SR:6.2f}s  average {20 * np.log10(np.sqrt((x ** 2).mean())):.0f} dB")
