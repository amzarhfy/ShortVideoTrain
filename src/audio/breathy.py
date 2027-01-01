"""Make a 16-bit mono WAV breathy, in place: swap part of the voice's buzz for noise shaped like the same words.

Needs numpy, so voices.py runs it in VoiceStudio's Python:  python breathy.py FILE.wav AMOUNT   (0 = unchanged, 1 = almost a whisper)
"""
import sys, wave

import numpy as np

path, amount = sys.argv[1], float(sys.argv[2])
with wave.open(path) as w:
    params, x = w.getparams(), np.frombuffer(w.readframes(w.getnframes()), "<i2").astype(float)
N, HOP = 2048, 512
win = np.hanning(N + 1)[:N]
freq = np.fft.rfftfreq(N, 1 / params.framerate)
high = np.clip((freq - 400) / 1600, 0, 1)  # breath takes over from 400 Hz up to 2 kHz; the deep part stays voiced
noise = np.random.default_rng(1)
pad = np.pad(x, N)
out, norm = np.zeros(len(pad)), np.zeros(len(pad))
for i in range(0, len(pad) - N, HOP):
    X = np.fft.rfft(pad[i:i + N] * win)
    cep = np.fft.irfft(np.log(np.abs(X) + 1))
    keep = int(params.framerate * 0.002)  # shorter than one pitch period: the shape of the mouth without the pitch
    cep[keep:-keep] = 0
    shape = np.exp(np.fft.rfft(cep).real)
    hiss = shape * (noise.normal(size=len(X)) + 1j * noise.normal(size=len(X)))
    power = np.abs(X) ** 2
    voiced = power[freq < 1000].sum() / (power.sum() + 1)  # near 0 in an "s", which is hiss already
    hiss *= 1 + 4 * high * voiced
    Y = X * (1 - amount * 0.85 * high) + hiss * amount * (0.15 + 0.85 * high)
    out[i:i + N] += np.fft.irfft(Y) * win
    norm[i:i + N] += win ** 2
y = (out / np.maximum(norm, 1e-3))[N:-N]
y *= min(1, 32000 / np.abs(y).max())
with wave.open(path, "wb") as w:
    w.setparams(params)
    w.writeframes(y.astype("<i2").tobytes())
