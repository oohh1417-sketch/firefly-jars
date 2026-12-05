#!/usr/bin/env python3
"""Makes the music and sound effects of each Jar World region, from code (nothing to license).

  python3 game/tools/make_region_audio.py      (needs numpy; ffmpeg for the web copies)

Writes game/audio/<region>/music.wav (a seamless loop) and sfx_select / sfx_drop / sfx_pour /
sfx_twinkle / sfx_jar_done / sfx_win.wav for reef, sunpetal, grove, candy, space, carnival,
rainy, clockwork and volcano (--only carnival,rainy makes just those).
Firefly Night keeps the original sounds (tools/make_audio.py). With --web <folder> it also writes
small .mp3 copies there for the web test page.
"""
import os, sys, wave, subprocess
import numpy as np

SR = 22050
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "audio")
rng = np.random.default_rng(7)


def hz(m):
    return 440.0 * 2 ** ((m - 69) / 12)


def T(d):
    return np.arange(int(d * SR)) / SR


def env(n, a, r):
    e = np.ones(n)
    a = max(1, min(n, int(a * SR))); r = max(1, min(n, int(r * SR)))
    e[:a] = np.linspace(0, 1, a)
    e[-r:] *= np.linspace(1, 0, r)
    return e


def add(buf, sig, at, gain=1.0):
    """Adds sig at time `at`, wrapping around the end so loops stay seamless."""
    i = int(at * SR) % len(buf)
    n = len(sig)
    end = i + n
    if end <= len(buf):
        buf[i:end] += sig * gain
    else:
        cut = len(buf) - i
        buf[i:] += sig[:cut] * gain
        rest = sig[cut:]
        buf[:len(rest)] += rest[:len(buf)] * gain


def fft_filter(sig, lo=0.0, hi=None):
    """Band filter in the frequency domain (circular, so a loop stays seamless)."""
    F = np.fft.rfft(sig)
    f = np.fft.rfftfreq(len(sig), 1 / SR)
    m = np.ones_like(f)
    if hi:
        m *= 1 / (1 + (f / hi) ** 4)
    if lo:
        m *= 1 / (1 + (lo / np.maximum(f, 1e-3)) ** 4)
    return np.fft.irfft(F * m, len(sig))


def echo(buf, delay, fb, mix, loop=True):
    d = int(delay * SR)
    out = buf.copy(); tap = buf.copy()
    for _ in range(6):
        tap = (np.roll(tap, d) if loop else np.concatenate([np.zeros(d), tap[:-d]])) * fb
        out += tap * mix
    return out


def save(path, sig, peak=0.85):
    sig = sig / (np.max(np.abs(sig)) + 1e-9) * peak
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with wave.open(path, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((sig * 32767).astype(np.int16).tobytes())


# ---------- instruments ----------
def sine(f, d):
    return np.sin(2 * np.pi * f * T(d))


def sweep(f0, f1, d, curve=1.0):
    t = T(d); u = (t / d) ** curve
    f = f0 + (f1 - f0) * u
    return np.sin(2 * np.pi * np.cumsum(f) / SR)


def pluck(f, d, bright=0.35, decay=3.2):
    t = T(d)
    s = np.sin(2 * np.pi * f * t) + bright * np.sin(4 * np.pi * f * t) * np.exp(-t * 9) + 0.12 * np.sin(2 * np.pi * f * 4.01 * t) * np.exp(-t * 20)
    return s * np.exp(-t * decay) * env(len(t), 0.004, 0.05)


def marimba(f, d=0.6):
    t = T(d)
    s = np.sin(2 * np.pi * f * t) + 0.35 * np.sin(2 * np.pi * f * 4 * t) * np.exp(-t * 30)
    return s * np.exp(-t * 6) * env(len(t), 0.002, 0.05)


def bell(f, d=2.0, decay=2.5):
    t = T(d)
    s = np.sin(2 * np.pi * f * t) + 0.5 * np.sin(2 * np.pi * f * 2.76 * t) * np.exp(-t * 3) + 0.25 * np.sin(2 * np.pi * f * 5.4 * t) * np.exp(-t * 6)
    return s * np.exp(-t * decay) * env(len(t), 0.002, 0.1)


def toy(f, d=0.35):
    t = T(d)
    s = np.sin(2 * np.pi * f * t) + 0.6 * np.sin(2 * np.pi * f * 3.0 * t) * np.exp(-t * 18) + 0.3 * np.sin(2 * np.pi * f * 5.1 * t) * np.exp(-t * 30)
    return s * np.exp(-t * 9) * env(len(t), 0.001, 0.03)


def flute(f, d):
    t = T(d)
    vib = 1 + 0.006 * np.sin(2 * np.pi * 5 * t) * np.clip(t * 3, 0, 1)
    ph = 2 * np.pi * np.cumsum(f * vib) / SR
    s = np.sin(ph) + 0.18 * np.sin(2 * ph) + 0.05 * np.sin(3 * ph)
    s += 0.04 * fft_filter(rng.standard_normal(len(t)), 800, 3000) * np.exp(-t * 6)
    return s * env(len(t), 0.06, min(0.25, d * 0.4))


def synth(f, d, decay=4.0):
    t = T(d)
    s = sum(np.sin(2 * np.pi * f * k * t) / k for k in (1, 3, 5, 7)) * 0.8
    return s * np.exp(-t * decay) * env(len(t), 0.005, 0.05)


def pad(fs, d, wobble=0.0, bright=0.18):
    t = T(d)
    s = np.zeros_like(t)
    for f in fs:
        for det in (-0.7, 0.7):
            ff = (f + det) * (1 + wobble * np.sin(2 * np.pi * 0.3 * t))
            ph = 2 * np.pi * np.cumsum(ff) / SR
            s += np.sin(ph) + bright * np.sin(2 * ph)
    s /= len(fs) * 2
    return s * env(len(t), d * 0.35, d * 0.4)


def noise(d):
    return rng.standard_normal(int(d * SR))


def bloop(f0, f1, d=0.12):
    return sweep(f0, f1, d, 0.6) * np.exp(-T(d) * (4 / d)) * env(int(d * SR), 0.003, 0.02)


def chirp_bird(base=2800, d=0.18):
    t = T(d)
    f = base + 900 * np.sin(2 * np.pi * 28 * t) * np.exp(-t * 6) + 1200 * t / d
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * env(len(t), 0.005, 0.05) * np.exp(-t * 6)


def music(bpm, bars):
    beat = 60 / bpm
    return np.zeros(int(round(bars * 4 * beat * SR))), beat


# ---------- the five regions ----------
def reef():
    buf, B = music(80, 8)
    chords = [[62, 66, 69, 73, 76], [59, 62, 66, 69, 73], [55, 59, 62, 66, 69], [57, 61, 64, 66, 69]]
    for c, ch in enumerate(chords):
        add(buf, pad([hz(m) for m in ch[:4]], 8 * B + 1.5, wobble=0.004), c * 8 * B, 0.5)
        add(buf, pluck(hz(ch[0] - 24), 2.5, 0.1, 1.5), c * 8 * B, 0.5)
        add(buf, pluck(hz(ch[0] - 24), 2.0, 0.1, 1.5), c * 8 * B + 4 * B, 0.35)
    pent = [62, 64, 66, 69, 71, 74, 76, 78]
    mel = [0, 2, 4, 3, 5, 4, 2, 1, 3, 2, 0, 1, 4, 6, 5, 3]
    for k in range(32):
        n = pent[mel[k % 16]] + (12 if k % 8 == 6 else 0)
        if k % 4 != 3:
            add(buf, marimba(hz(n), 0.9), k * B, 0.32)
    for k in range(40):
        add(buf, bloop(220 + rng.random() * 300, 600 + rng.random() * 900, 0.06 + rng.random() * 0.08), rng.random() * len(buf) / SR, 0.08 + rng.random() * 0.08)
    wav = fft_filter(noise(len(buf) / SR), 60, 500)
    t = np.arange(len(buf)) / SR
    wav *= 0.5 + 0.5 * np.sin(2 * np.pi * t / (len(buf) / SR / 3)) ** 2
    buf += wav * 0.05
    buf = echo(fft_filter(buf, 30, 3500), 3 * B / 4, 0.35, 0.3)
    sfx = {
        "select": bloop(260, 760, 0.13) + np.concatenate([np.zeros(1500), bloop(500, 1100, 0.07)])[:int(0.13 * SR)] * 0.5,
        "drop": np.concatenate([bloop(1000, 230, 0.09) * 0.8, np.zeros(200)]) + np.concatenate([fft_filter(noise(0.05), 300, 2000) * np.exp(-T(0.05) * 60) * 0.25, np.zeros(int(0.09 * SR) + 200 - int(0.05 * SR))]),
        "twinkle": bloop(600, 1500, 0.06),
    }
    pour = np.zeros(int(0.5 * SR))
    for k in range(6):
        add(pour, bloop(300 + 120 * k, 800 + 150 * k, 0.08), k * 0.065, 0.7)
    pour += fft_filter(noise(0.5), 400, 2500) * np.exp(-T(0.5) * 6) * 0.15
    sfx["pour"] = pour
    done = np.zeros(int(1.0 * SR))
    for k, m in enumerate([62, 66, 69, 74, 78]):
        add(done, bloop(hz(m) * 0.5, hz(m), 0.12) * 0.6, k * 0.08)
        add(done, marimba(hz(m), 0.5) * 0.5, k * 0.08)
    sfx["jar_done"] = echo(done, 0.12, 0.3, 0.3, False)
    win = np.zeros(int(2.2 * SR))
    for k, m in enumerate([62, 66, 69, 74, 69, 74, 78, 81]):
        add(win, marimba(hz(m), 0.8), k * 0.12, 0.6)
    for k in range(14):
        add(win, bloop(300 + rng.random() * 400, 900 + rng.random() * 900, 0.08), 0.2 + rng.random() * 1.6, 0.3)
    sfx["win"] = echo(win, 0.18, 0.3, 0.3, False)
    return buf, sfx


def sunpetal():
    buf, B = music(100, 8)
    chords = [[60, 64, 67], [57, 60, 64], [53, 57, 60], [55, 59, 62]]
    for c, ch in enumerate(chords):
        for bar in range(2):
            for k, beat in enumerate([0, 1, 1.5, 2, 3, 3.5]):
                at = (c * 8 + bar * 4 + beat) * B
                for j, m in enumerate(ch + [ch[0] + 12]):
                    add(buf, pluck(hz(m), 0.6, 0.5, 5.0), at + j * 0.012, 0.16 if k % 2 == 0 else 0.11)
            add(buf, pluck(hz(ch[0] - 12), 0.9, 0.2, 3), (c * 8 + bar * 4) * B, 0.35)
            add(buf, pluck(hz(ch[0] - 12 + 7), 0.9, 0.2, 3), (c * 8 + bar * 4 + 2) * B, 0.3)
    melody = [(72, 1), (74, .5), (76, .5), (79, 1), (76, 1), (77, 1), (76, .5), (74, .5), (72, 2), (69, 1), (72, 1), (74, 2), (71, 1), (74, 1),
              (72, 1), (74, .5), (76, .5), (79, 1.5), (81, .5), (79, 1), (77, 1), (76, 1), (74, 1), (72, 1), (74, 1), (76, 2), (74, 1), (71, 1), (72, 2)]
    at = 0.0
    for m, d in melody:
        if at >= 32: break
        add(buf, flute(hz(m), d * B * 0.95), at * B, 0.3)
        at += d
    for k in range(64):
        add(buf, fft_filter(noise(0.05), 5000, 9000) * np.exp(-T(0.05) * 70), k * B / 2, 0.06 if k % 2 else 0.1)
    for k in range(5):
        add(buf, chirp_bird(2600 + rng.random() * 800, 0.16), 1.5 + k * 3.7 + rng.random(), 0.05)
    buf = echo(buf, 3 * B / 4, 0.25, 0.2)
    rust = lambda d: fft_filter(noise(d), 2000, 7000) * env(int(d * SR), 0.01, d * 0.7)
    sfx = {
        "select": marimba(hz(84), 0.25) * 0.7 + np.concatenate([rust(0.08) * 0.25, np.zeros(int(0.25 * SR) - int(0.08 * SR))]),
        "drop": pluck(hz(67), 0.22, 0.2, 14) * 0.9,
        "twinkle": chirp_bird(3000, 0.12),
        "pour": fft_filter(noise(0.4), 1500, 6000) * env(int(0.4 * SR), 0.12, 0.25) * 0.3,
    }
    done = np.zeros(int(1.1 * SR))
    for k, m in enumerate([72, 76, 79, 84]):
        add(done, flute(hz(m), 0.35), k * 0.09, 0.5)
    sfx["jar_done"] = done
    win = np.zeros(int(2.4 * SR))
    for k, m in enumerate([60, 64, 67, 72]):
        add(win, pluck(hz(m), 1.2, 0.5, 3), k * 0.02, 0.4)
    for k, (m, d) in enumerate([(72, .15), (76, .15), (79, .15), (84, .6)]):
        add(win, flute(hz(m), d + 0.2), 0.15 + k * 0.17, 0.5)
    add(win, chirp_bird(3000, 0.2), 1.3, 0.2)
    sfx["win"] = win
    return buf, sfx


def grove():
    buf, B = music(66, 8)
    chords = [[52, 55, 59, 66], [48, 52, 55, 59], [45, 48, 52, 55], [47, 52, 54, 57]]
    for c, ch in enumerate(chords):
        add(buf, pad([hz(m) for m in ch], 8 * B + 2.0, bright=0.1), c * 8 * B, 0.55)
        add(buf, sine(hz(ch[0] - 12), 8 * B) * env(int(8 * B * SR), 1.0, 1.5), c * 8 * B, 0.25)
    scale = [64, 67, 71, 74, 76, 79, 83]
    pat = [0, None, 2, 4, None, 3, None, 1, 5, None, 4, 2, None, 6, None, 3]
    for k in range(32):
        p = pat[k % 16]
        if p is not None:
            add(buf, bell(hz(scale[p]), 2.5, 2.0), k * B, 0.22)
    wind = fft_filter(noise(len(buf) / SR), 200, 1200)
    t = np.arange(len(buf)) / SR
    buf += wind * (0.5 + 0.5 * np.sin(2 * np.pi * t / (len(buf) / SR / 2))) * 0.03
    buf = echo(buf, B, 0.45, 0.35)
    sfx = {
        "select": bell(hz(88), 0.5, 9) * 0.8,
        "drop": bell(hz(76), 0.4, 12),
        "twinkle": bell(hz(96), 0.25, 18) * 0.6,
    }
    pour = np.zeros(int(0.7 * SR))
    for k, m in enumerate([91, 88, 84, 81]):
        add(pour, bell(hz(m), 0.4, 10), k * 0.07, 0.5)
    sfx["pour"] = pour
    done = np.zeros(int(1.6 * SR))
    for k, m in enumerate([76, 79, 83, 88, 91]):
        add(done, bell(hz(m), 1.0, 4), k * 0.08, 0.5)
    sfx["jar_done"] = echo(done, 0.15, 0.35, 0.3, False)
    win = np.zeros(int(2.8 * SR))
    for k, m in enumerate([64, 67, 71, 76, 79, 83, 88]):
        add(win, bell(hz(m), 2.0, 2.2), k * 0.11, 0.45)
    sfx["win"] = echo(win, 0.2, 0.35, 0.3, False)
    return buf, sfx


def candy():
    buf, B = music(112, 8)
    chords = [[65, 69, 72], [62, 65, 69], [58, 62, 65], [60, 64, 67]]
    for c, ch in enumerate(chords):
        for bar in range(2):
            b0 = (c * 8 + bar * 4) * B
            add(buf, pluck(hz(ch[0] - 24), 0.3, 0.6, 12), b0, 0.5)
            add(buf, pluck(hz(ch[0] - 17), 0.3, 0.6, 12), b0 + 2 * B, 0.45)
            for k in [1, 3]:
                for m in ch:
                    add(buf, toy(hz(m), 0.2), b0 + k * B, 0.1)
            for k in range(4):
                add(buf, sine(70, 0.12) * np.exp(-T(0.12) * 35) if k % 2 == 0 else fft_filter(noise(0.08), 1500, 6000) * np.exp(-T(0.08) * 40) * 0.6, b0 + k * B, 0.4)
    mel = [77, 81, 84, 81, 79, 77, 74, None, 74, 77, 81, 79, 77, 74, 72, None, 70, 74, 77, 74, 72, 70, 69, None, 72, 76, 79, 76, 77, None, 77, None]
    for k, m in enumerate(mel * 2):
        if m:
            add(buf, toy(hz(m), 0.3), k * B / 2, 0.3)
    sfx = {
        "select": np.concatenate([fft_filter(noise(0.02), 800, 5000) * 0.5, sweep(700, 250, 0.08) * np.exp(-T(0.08) * 30)]),
        "drop": sweep(500, 260, 0.25) * (1 + 0.3 * np.sin(2 * np.pi * 18 * T(0.25))) * np.exp(-T(0.25) * 10),
        "twinkle": sweep(1200, 1900, 0.07) * env(int(0.07 * SR), 0.005, 0.03),
        "pour": sweep(500, 1400, 0.35, 1.5) * env(int(0.35 * SR), 0.02, 0.08) * 0.8,
    }
    done = np.zeros(int(0.9 * SR))
    for k, m in enumerate([77, 81, 84, 89]):
        add(done, toy(hz(m), 0.4), k * 0.07, 0.6)
    sfx["jar_done"] = done
    win = np.zeros(int(2.0 * SR))
    for k, m in enumerate([77, 81, 84, 81, 84, 89, 93]):
        add(win, toy(hz(m), 0.5), k * 0.12, 0.5)
    add(win, sweep(400, 1600, 0.4, 1.5) * env(int(0.4 * SR), 0.02, 0.1), 0.9, 0.3)
    sfx["win"] = win
    return buf, sfx


def space():
    buf, B = music(70, 8)
    chords = [[57, 60, 64, 71], [53, 57, 64, 67], [48, 55, 59, 64], [52, 55, 59, 62]]
    for c, ch in enumerate(chords):
        p = pad([hz(m) for m in ch], 8 * B + 2.0, wobble=0.002, bright=0.35)
        add(buf, fft_filter(p, 40, 1800), c * 8 * B, 0.5)
        add(buf, sine(hz(ch[0] - 24), 8 * B) * env(int(8 * B * SR), 0.5, 1.0), c * 8 * B, 0.35)
        arp = [ch[0] + 12, ch[1] + 12, ch[2] + 12, ch[3] + 12, ch[2] + 12, ch[1] + 12]
        for k in range(32):
            add(buf, synth(hz(arp[k % 6]), 0.25, 9), c * 8 * B + k * B / 4, 0.12)
    buf = echo(fft_filter(buf, 30, 4000), 3 * B / 4, 0.45, 0.35)
    sfx = {
        "select": synth(880, 0.06, 20) * 0.6 + np.concatenate([np.zeros(int(0.05 * SR)), synth(1320, 0.08, 25)])[:int(0.06 * SR)] * 0.5,
        "drop": sweep(420, 120, 0.22) * np.exp(-T(0.22) * 12),
        "twinkle": synth(1760, 0.05, 40) * 0.5,
        "pour": echo(np.concatenate([sweep(1500, 300, 0.3) * np.exp(-T(0.3) * 8) * 0.6, np.zeros(int(0.3 * SR))]), 0.09, 0.4, 0.4, False),
    }
    done = np.zeros(int(1.2 * SR))
    for k, m in enumerate([69, 72, 76, 81, 84]):
        add(done, synth(hz(m), 0.4, 7), k * 0.07, 0.5)
    sfx["jar_done"] = echo(done, 0.12, 0.35, 0.3, False)
    win = np.zeros(int(2.6 * SR))
    for k, m in enumerate([57, 64, 69, 72, 76, 81, 84, 88]):
        add(win, synth(hz(m), 0.8, 4), k * 0.1, 0.4)
    add(win, fft_filter(pad([hz(69), hz(76), hz(81)], 1.6, bright=0.3), 40, 2500), 0.6, 0.4)
    sfx["win"] = echo(win, 0.18, 0.35, 0.3, False)
    return buf, sfx


# ---------- chapters 7 to 10 ----------
def organ(f, d):
    """A small fairground organ: bright square-ish pipe with a little tremolo."""
    t = T(d)
    s = sum(np.sin(2 * np.pi * f * k * t) / k for k in (1, 2, 3, 4, 6)) * (1 + 0.15 * np.sin(2 * np.pi * 6.5 * t))
    return s * env(len(t), 0.01, min(0.08, d * 0.3))


def piano(f, d=1.5):
    t = T(d)
    s = np.sin(2 * np.pi * f * t) + 0.4 * np.sin(4 * np.pi * f * t) * np.exp(-t * 3) + 0.15 * np.sin(6 * np.pi * f * t) * np.exp(-t * 6)
    return s * np.exp(-t * 2.2) * env(len(t), 0.003, 0.15)


def tick(hi=True):
    d = 0.03
    return fft_filter(noise(d), 2500 if hi else 1200, 8000 if hi else 4000) * np.exp(-T(d) * 160)


def drum(f0=90, d=0.5):
    return sweep(f0 * 1.8, f0, d, 0.3) * np.exp(-T(d) * 7) * env(int(d * SR), 0.002, 0.05)


def carnival():
    buf, B = music(132, 12)   # an oom-pah-pah waltz, 3 beats a bar
    bar = 3 * B
    chords = [[60, 64, 67], [55, 59, 62], [60, 64, 67], [53, 57, 60], [55, 59, 62], [60, 64, 67], [57, 60, 64], [55, 59, 62]]
    nb = int(len(buf) / SR / bar)
    for b in range(nb):
        ch = chords[b % len(chords)]
        add(buf, organ(hz(ch[0] - 24), B * 0.8), b * bar, 0.4)
        for k in (1, 2):
            for m in ch:
                add(buf, organ(hz(m - 12), B * 0.5), b * bar + k * B, 0.09)
    mel = [72, 76, 79, 79, 77, 76, 74, 74, 71, 72, 74, 76, 77, 79, 81, 79, 77, 76, 74, 76, 72, 71, 72, None]
    for k in range(nb * 3):
        m = mel[k % len(mel)]
        if m:
            add(buf, organ(hz(m), B * 0.9), k * B, 0.2)
        if k % 3 == 0:
            add(buf, fft_filter(noise(0.06), 3000, 9000) * np.exp(-T(0.06) * 50), k * B, 0.1)
    buf = echo(fft_filter(buf, 40, 5000), B, 0.2, 0.18)
    sfx = {
        "select": organ(hz(84), 0.08) * env(int(0.08 * SR), 0.003, 0.05),
        "drop": bloop(900, 300, 0.12),
        "twinkle": toy(hz(96), 0.15) * 0.6,
        "pour": sweep(300, 1100, 0.35, 0.8) * env(int(0.35 * SR), 0.02, 0.1) * 0.6 + fft_filter(noise(0.35), 2000, 6000) * env(int(0.35 * SR), 0.05, 0.2) * 0.1,
    }
    done = np.zeros(int(1.0 * SR))
    for k, m in enumerate([72, 76, 79, 84]):
        add(done, organ(hz(m), 0.2), k * 0.09, 0.5)
    sfx["jar_done"] = done
    win = np.zeros(int(2.4 * SR))
    for k, m in enumerate([67, 72, 76, 79, 76, 79, 84]):
        add(win, organ(hz(m), 0.25 if k < 6 else 0.9), k * 0.14, 0.5)
    for k in range(12):
        add(win, bloop(500 + rng.random() * 600, 1200 + rng.random() * 800, 0.06), 0.3 + rng.random() * 1.6, 0.25)
    sfx["win"] = win
    return buf, sfx


def rainy():
    buf, B = music(72, 8)
    chords = [[57, 60, 64, 67], [53, 57, 60, 64], [48, 52, 55, 59], [50, 53, 57, 60]]
    for c, ch in enumerate(chords):
        for bar in range(2):
            b0 = (c * 8 + bar * 4) * B
            add(buf, piano(hz(ch[0] - 12), 3.0), b0, 0.35)
            for k, m in enumerate(ch):
                add(buf, piano(hz(m), 2.0), b0 + B + k * B * 0.5, 0.14)
    mel = [76, None, 74, 72, None, 71, 72, None, 69, None, 72, 74, 76, None, 79, 77]
    for k in range(32):
        m = mel[k % 16]
        if m:
            add(buf, piano(hz(m), 1.4), k * B, 0.18)
    rain = fft_filter(noise(len(buf) / SR), 1500, 7000) * 0.05
    for k in range(120):
        add(rain, fft_filter(noise(0.02), 2000, 6000) * np.exp(-T(0.02) * 200), rng.random() * len(buf) / SR, 0.15)
    buf += rain
    buf = echo(buf, 3 * B / 4, 0.3, 0.25)
    drip = lambda f: sweep(f, f * 1.8, 0.07, 0.5) * np.exp(-T(0.07) * 50)
    sfx = {
        "select": drip(900) * 0.9,
        "drop": drip(600) + np.concatenate([np.zeros(600), drip(1100) * 0.4])[:int(0.07 * SR)],
        "twinkle": drip(1500) * 0.6,
        "pour": fft_filter(noise(0.45), 800, 5000) * env(int(0.45 * SR), 0.05, 0.25) * 0.4,
    }
    done = np.zeros(int(1.3 * SR))
    for k, m in enumerate([72, 76, 79, 83]):
        add(done, piano(hz(m), 1.0), k * 0.1, 0.45)
    sfx["jar_done"] = done
    win = np.zeros(int(2.6 * SR))
    for k, m in enumerate([60, 64, 67, 71, 72, 76, 79]):
        add(win, piano(hz(m), 1.6), k * 0.12, 0.4)
    sfx["win"] = echo(win, 0.2, 0.3, 0.3, False)
    return buf, sfx


def clockwork():
    buf, B = music(96, 8)
    chords = [[62, 65, 69], [58, 62, 65], [60, 64, 67], [57, 61, 64]]
    for c, ch in enumerate(chords):
        add(buf, pad([hz(m - 12) for m in ch], 8 * B + 1.0, bright=0.08), c * 8 * B, 0.3)
        add(buf, pluck(hz(ch[0] - 24), 1.5, 0.1, 2), c * 8 * B, 0.4)
        add(buf, pluck(hz(ch[0] - 24), 1.5, 0.1, 2), c * 8 * B + 4 * B, 0.3)
        arp = [ch[0] + 12, ch[1] + 12, ch[2] + 12, ch[1] + 24, ch[2] + 12, ch[1] + 12]
        for k in range(16):
            add(buf, marimba(hz(arp[k % 6]) * 2, 0.3), c * 8 * B + k * B / 2, 0.09)
    for k in range(64):   # the tick-tock
        add(buf, tick(k % 2 == 0), k * B / 2, 0.35)
    mel = [86, 84, 81, 84, 86, None, 89, 88, 86, 84, None, 81, 82, 84, 86, None]
    for k in range(32):
        m = mel[k % 16]
        if m:
            add(buf, bell(hz(m), 1.0, 5), k * B, 0.12)
    buf = echo(buf, B / 2, 0.25, 0.2)
    sfx = {
        "select": tick(True) * 0.8 + np.concatenate([np.zeros(int(0.05 * SR)), tick(False)])[:int(0.03 * SR)],
        "drop": np.concatenate([tick(False), np.zeros(int(0.04 * SR)), tick(True) * 0.7]) + 0.0,
        "twinkle": bell(hz(98), 0.2, 20) * 0.5,
    }
    pour = np.zeros(int(0.5 * SR))
    for k in range(8):
        add(pour, tick(k % 2 == 0), k * 0.05, 0.8)
    sfx["pour"] = pour
    done = np.zeros(int(1.2 * SR))
    for k, m in enumerate([74, 77, 81, 86]):
        add(done, bell(hz(m), 0.8, 5), k * 0.08, 0.45)
    add(done, tick(True), 0.0, 0.6)
    sfx["jar_done"] = done
    win = np.zeros(int(2.6 * SR))
    for k, m in enumerate([62, 65, 69, 74, 77, 81, 86]):
        add(win, bell(hz(m), 1.6, 3), k * 0.11, 0.4)
    for k in range(10):
        add(win, tick(k % 2 == 0), 1.0 + k * 0.1, 0.5)
    sfx["win"] = echo(win, 0.15, 0.3, 0.25, False)
    return buf, sfx


def volcano():
    buf, B = music(84, 8)
    chords = [[52, 55, 59], [53, 57, 60], [52, 55, 59], [50, 53, 57]]
    for c, ch in enumerate(chords):
        add(buf, pad([hz(m - 12) for m in ch], 8 * B + 1.5, wobble=0.003, bright=0.25), c * 8 * B, 0.4)
        add(buf, sine(hz(ch[0] - 24), 8 * B) * env(int(8 * B * SR), 0.5, 1.0), c * 8 * B, 0.3)
    for k in range(32):   # big drums
        b0 = k * B
        add(buf, drum(70, 0.6), b0, 0.55 if k % 4 == 0 else 0.0)
        if k % 4 == 2:
            add(buf, drum(110, 0.35), b0, 0.4)
            add(buf, drum(110, 0.35), b0 + B / 2, 0.3)
        add(buf, fft_filter(noise(0.04), 1500, 5000) * np.exp(-T(0.04) * 60), b0 + B / 2, 0.08)
    mel = [64, None, 65, 67, None, 64, 62, None, 64, None, 71, 69, 67, None, 65, 64]
    for k in range(32):
        m = mel[k % 16]
        if m:
            add(buf, flute(hz(m), B * 0.9), k * B, 0.18)
    rumble = fft_filter(noise(len(buf) / SR), 20, 120)
    buf += rumble * 0.08
    buf = echo(fft_filter(buf, 25, 4500), B, 0.3, 0.25)
    crackle = lambda d: fft_filter(noise(d), 1500, 6000) * (rng.random(int(d * SR)) > 0.985) * 3.0
    sfx = {
        "select": drum(160, 0.12) * 0.7 + fft_filter(noise(0.12), 2000, 6000) * np.exp(-T(0.12) * 40) * 0.2,
        "drop": drum(120, 0.25),
        "twinkle": crackle(0.15) * 0.6 + sweep(800, 1400, 0.15) * np.exp(-T(0.15) * 25) * 0.3,
        "pour": fft_filter(noise(0.5), 200, 2500) * env(int(0.5 * SR), 0.1, 0.25) * 0.5 + crackle(0.5) * 0.3,
    }
    done = np.zeros(int(1.2 * SR))
    add(done, drum(80, 0.6), 0.0, 0.6)
    for k, m in enumerate([64, 67, 71, 76]):
        add(done, flute(hz(m), 0.3), 0.05 + k * 0.09, 0.4)
    sfx["jar_done"] = done
    win = np.zeros(int(2.6 * SR))
    for k in range(4):
        add(win, drum(75 + k * 10, 0.5), k * 0.15, 0.5)
    for k, (m, d) in enumerate([(64, .2), (67, .2), (71, .2), (76, 1.0)]):
        add(win, flute(hz(m), d + 0.2), 0.65 + k * 0.17, 0.45)
    sfx["win"] = win
    return buf, sfx


def _sfx_set(inst, notes, sel=(700, 1200)):
    """select / drop / twinkle / pour / jar_done / win built from one instrument, for the journey worlds"""
    sfx = {
        "select": inst(hz(notes[2] + 12), 0.25) * 0.8,
        "drop": inst(hz(notes[0] + 12), 0.25) * 0.8,
        "twinkle": inst(hz(notes[4] + 24), 0.2) * 0.5,
    }
    pour = np.zeros(int(0.5 * SR))
    for k in range(5):
        add(pour, inst(hz(notes[k % len(notes)] + 12), 0.2), k * 0.07, 0.5)
    sfx["pour"] = pour
    done = np.zeros(int(1.2 * SR))
    for k, m in enumerate(notes[:4] + [notes[0] + 12]):
        add(done, inst(hz(m + 12), 0.6), k * 0.09, 0.5)
    sfx["jar_done"] = echo(done, 0.12, 0.25, 0.25, False)
    win = np.zeros(int(2.4 * SR))
    for k, m in enumerate(notes + [notes[0] + 12, notes[2] + 12, notes[4] + 12]):
        add(win, inst(hz(m + 12), 0.9), k * 0.12, 0.5)
    sfx["win"] = echo(win, 0.18, 0.3, 0.3, False)
    return sfx


def pirate():
    """a jolly sea shanty in 6/8: plucked bass, a squeeze-box melody and the waves"""
    buf, B = music(100, 8)
    chords = [[50, 57, 62, 65], [48, 55, 60, 64], [46, 53, 58, 62], [45, 52, 57, 61]]
    for c, ch in enumerate(chords):
        for bar in range(2):
            b0 = (c * 8 + bar * 4) * B
            for k in range(6):
                add(buf, pluck(hz(ch[0] - 12 if k % 3 == 0 else ch[1]), 0.6, 0.2, 4.0), b0 + k * B * 2 / 3, 0.3 if k % 3 == 0 else 0.15)
            add(buf, organ(hz(ch[2]), 2.6) + organ(hz(ch[3]), 2.6), b0, 0.06)
    mel = [62, 62, 64, 65, 64, 62, 60, 60, 62, 64, 62, 60, 58, 60, 62, 57, 62, 65, 69, 67, 65, 64, 62, 64, 65, 64, 62, 61, 62, None, 57, None]
    for k, m in enumerate(mel * 1):
        if m:
            add(buf, organ(hz(m + 12), B * 0.6), k * B, 0.12)
    sea = fft_filter(noise(len(buf) / SR), 80, 900)
    t = np.arange(len(buf)) / SR
    sea *= 0.3 + 0.7 * np.sin(np.pi * t / 4.0) ** 2
    buf += sea * 0.05
    buf = echo(buf, B / 2, 0.2, 0.2)
    return buf, _sfx_set(lambda f, d: pluck(f, d, 0.3, 5.0), [62, 65, 69, 72, 74])


def beach():
    """sunny ukulele strums, a steel-drum tune and gentle surf"""
    buf, B = music(104, 8)
    chords = [[60, 64, 67, 72], [57, 60, 64, 69], [53, 57, 60, 65], [55, 59, 62, 67]]
    for c, ch in enumerate(chords):
        for bar in range(2):
            b0 = (c * 8 + bar * 4) * B
            for k, st in enumerate([0, 1, 1.5, 2.5, 3]):
                for j, m in enumerate(ch):
                    add(buf, pluck(hz(m), 0.8, 0.45, 5.0), b0 + st * B + j * 0.012, 0.07)
            add(buf, pluck(hz(ch[0] - 12), 1.5, 0.1, 2.5), b0, 0.3)
    pent = [72, 74, 76, 79, 81, 84]
    mel = [0, 2, 3, 2, 4, 3, 2, 0, 1, 2, 4, 5, 4, 2, 3, 1]
    for k in range(32):
        if k % 4 != 3:
            add(buf, marimba(hz(pent[mel[k % 16]]), 0.7), k * B, 0.16)
    surf = fft_filter(noise(len(buf) / SR), 300, 4000)
    t = np.arange(len(buf)) / SR
    surf *= np.clip(np.sin(2 * np.pi * t / 6.0), 0, 1) ** 3
    buf += surf * 0.06
    buf = echo(buf, 3 * B / 4, 0.25, 0.25)
    return buf, _sfx_set(lambda f, d: marimba(f, d), [60, 64, 67, 72, 76])


def farm():
    """a bouncy banjo hoedown with a whistle and a clucking hen"""
    buf, B = music(118, 8)
    chords = [[55, 59, 62], [60, 64, 67], [55, 59, 62], [62, 66, 69]]
    for c, ch in enumerate(chords):
        for bar in range(2):
            b0 = (c * 8 + bar * 4) * B
            for k in range(8):
                m = ch[[0, 2, 1, 2, 0, 2, 1, 2][k]] + (12 if k % 2 else 0)
                add(buf, pluck(hz(m), 0.4, 0.55, 8.0), b0 + k * B * 0.5, 0.14)
            for k in range(4):
                add(buf, pluck(hz(ch[0] - 12 if k % 2 == 0 else ch[2] - 12), 0.6, 0.1, 4.0), b0 + k * B, 0.28)
    mel = [67, 71, 74, 71, 72, 71, 69, 67, 69, 72, 76, 74, 72, 71, 69, None, 67, 71, 74, 79, 78, 76, 74, 72, 71, 69, 67, 66, 67, None, None, None]
    for k, m in enumerate(mel):
        if m:
            add(buf, flute(hz(m + 12), B * 0.8), k * B, 0.1)
    cluck = lambda: fft_filter(noise(0.06), 700, 2500) * np.exp(-T(0.06) * 50)
    for k in range(6):
        at = rng.random() * len(buf) / SR
        for j in range(3):
            add(buf, cluck(), at + j * 0.09, 0.08)
    return buf, _sfx_set(lambda f, d: pluck(f, d, 0.55, 7.0), [67, 71, 74, 79, 83])


def tea():
    """a dainty music-box waltz with soft piano"""
    buf, B = music(90, 8)
    chords = [[60, 64, 67], [65, 69, 72], [62, 65, 69], [67, 71, 74]]
    for c, ch in enumerate(chords):
        for bar in range(8 // 3 * 0 + 2):
            b0 = (c * 8 + bar * 4) * B
            for k in range(4):
                add(buf, piano(hz(ch[0] - 12), 1.2) if k == 0 else piano(hz(ch[1 + k % 2]), 0.8), b0 + k * B, 0.2 if k == 0 else 0.1)
    mel = [76, 79, 84, 83, 81, 79, 77, 76, 77, 81, 84, 83, 79, 77, 76, 74, 76, 79, 84, 88, 86, 84, 83, 81, 79, 83, 86, 84, None, 79, 76, None]
    for k, m in enumerate(mel):
        if m:
            add(buf, bell(hz(m), 1.2, 4.0), k * B, 0.16)
    buf = echo(buf, B / 2, 0.3, 0.3)
    return buf, _sfx_set(lambda f, d: bell(f, max(d, 0.5), 5.0), [72, 76, 79, 84, 88])


def treetop():
    """a sunny wooden folk tune: marimba and plucked strings, with a soft knock like a wooden ladder"""
    buf, B = music(100, 8)
    chords = [[60, 64, 67], [55, 59, 62], [57, 60, 64], [53, 57, 60]]
    for c, ch in enumerate(chords):
        add(buf, pad([hz(m - 12) for m in ch], 8 * B + 1.0, bright=0.1), c * 8 * B, 0.22)
        for bar in range(2):
            b0 = (c * 8 + bar * 4) * B
            add(buf, pluck(hz(ch[0] - 24), 1.2, 0.2, 2.5), b0, 0.35)
            add(buf, pluck(hz(ch[0] - 17), 1.0, 0.2, 2.5), b0 + 2 * B, 0.25)
            for k in range(8):
                add(buf, marimba(hz(ch[k % 3] + 12), 0.35), b0 + k * B / 2, 0.08)
    mel = [72, 74, 76, None, 79, 76, 74, None, 72, 71, 72, 74, 76, None, 74, None,
           72, 74, 76, 79, 81, None, 79, 76, 77, 76, 74, 72, 74, None, 72, None]
    for k, m in enumerate(mel):
        if m:
            add(buf, pluck(hz(m), 0.9, 0.45, 3.0), k * B, 0.16)
    for k in range(16):
        add(buf, tick(k % 2 == 0) * 0.5, k * 2 * B + B, 0.25)
    buf = echo(buf, B * 0.75, 0.22, 0.2)
    return buf, _sfx_set(lambda f, d: marimba(f, max(d, 0.3)), [60, 64, 67, 72, 76])


def jungle():
    """a warm jungle groove: marimba melody over a plucked bass and a soft shaker"""
    buf, B = music(108, 8)
    chords = [[62, 65, 69], [60, 64, 67], [58, 62, 65], [60, 64, 67]]
    for c, ch in enumerate(chords):
        for bar in range(2):
            b0 = (c * 8 + bar * 4) * B
            for k, off in enumerate([0, 1.5, 2.5]):
                add(buf, pluck(hz(ch[0] - 24), 0.8, 0.25, 3.0), b0 + off * B, 0.32 if k == 0 else 0.22)
            for k in range(4):
                add(buf, marimba(hz(ch[(k + 1) % 3]), 0.3), b0 + k * B + B / 2, 0.07)
    mel = [74, None, 77, 76, 74, None, 72, 74, 69, None, 72, None, 74, 77, 79, None,
           81, None, 79, 77, 76, None, 74, 72, 74, None, 76, 77, 74, None, None, None]
    for k, m in enumerate(mel):
        if m:
            add(buf, marimba(hz(m), 0.5), k * B, 0.17)
    shaker = lambda: fft_filter(noise(0.06), 4000, 9000) * np.exp(-T(0.06) * 60)
    for k in range(64):
        add(buf, shaker(), k * B / 2, 0.12 if k % 2 else 0.07)
    buf = echo(buf, B / 2, 0.2, 0.18)
    return buf, _sfx_set(lambda f, d: marimba(f, max(d, 0.3)), [62, 65, 69, 74, 77])


def dino():
    """a gentle giant's stroll: slow soft drum steps, a warm pad and a bell tune"""
    buf, B = music(84, 8)
    chords = [[55, 59, 62], [52, 55, 59], [48, 52, 55], [50, 54, 57]]
    for c, ch in enumerate(chords):
        add(buf, pad([hz(m - 12) for m in ch], 8 * B + 1.0, bright=0.12), c * 8 * B, 0.3)
        for bar in range(2):
            b0 = (c * 8 + bar * 4) * B
            add(buf, drum(70, 0.5), b0, 0.4)
            add(buf, drum(62, 0.5), b0 + 2 * B, 0.3)
            add(buf, pluck(hz(ch[0] - 24), 1.5, 0.15, 2.0), b0, 0.3)
    mel = [67, None, 69, 71, None, 74, 71, None, 69, None, 67, 64, 67, None, None, None,
           71, None, 74, 76, None, 74, 71, None, 69, 71, 69, 67, 66, None, 67, None]
    for k, m in enumerate(mel):
        if m:
            add(buf, bell(hz(m + 12), 1.4, 3.0), k * B, 0.13)
    buf = echo(buf, B, 0.25, 0.22)
    return buf, _sfx_set(lambda f, d: bell(f, max(d, 0.5), 4.0), [67, 71, 74, 79, 83])


def pumpkin():
    """a cozy autumn waltz: piano with a soft music-box bell on top"""
    buf, B = music(96, 8)
    chords = [[57, 60, 64], [53, 57, 60], [48, 52, 55], [55, 59, 62]]
    for c, ch in enumerate(chords):
        for bar in range(2):
            b0 = (c * 8 + bar * 4) * B
            add(buf, piano(hz(ch[0] - 12), 2.0), b0, 0.25)
            for k in range(1, 4):
                add(buf, piano(hz(ch[k % 3] + (12 if k == 3 else 0)), 0.9), b0 + k * B, 0.09)
    mel = [76, None, 72, 74, 76, 77, 76, None, 72, None, 69, 72, 71, None, None, None,
           74, None, 76, 77, 79, 77, 76, None, 74, 72, 71, 72, 69, None, None, None]
    for k, m in enumerate(mel):
        if m:
            add(buf, bell(hz(m + 12), 1.2, 4.0), k * B, 0.12)
            add(buf, piano(hz(m), 1.0), k * B, 0.08)
    buf = echo(buf, B * 0.75, 0.28, 0.25)
    return buf, _sfx_set(lambda f, d: bell(f, max(d, 0.5), 5.0), [69, 72, 76, 81, 84])


def _song(bpm, chords, mel, lead, lead_gain, comp, bass=True, oct=0, pad_gain=0.0, echo_d=0.5):
    """chapters 15-30: one shared shape (8 bars, 4 chords) with each world's own key, tempo, melody and instruments"""
    buf, B = music(bpm, 8)
    for c, ch in enumerate(chords):
        if pad_gain:
            add(buf, pad([hz(m - 12) for m in ch], 8 * B + 1.0, bright=0.12), c * 8 * B, pad_gain)
        for bar in range(2):
            b0 = (c * 8 + bar * 4) * B
            if bass:
                add(buf, pluck(hz(ch[0] - 24), 1.2, 0.2, 2.5), b0, 0.32)
                add(buf, pluck(hz(ch[2] - 24), 1.0, 0.2, 2.5), b0 + 2 * B, 0.22)
            comp(buf, b0, B, ch)
    for k, m in enumerate(mel):
        if m:
            add(buf, lead(hz(m + oct), B * 0.9), k * B, lead_gain)
    return echo(buf, B * echo_d, 0.22, 0.2), B


def toyshop():
    """a wind-up toy box tune: toy piano over a ticking little march"""
    def comp(buf, b0, B, ch):
        for k in range(4):
            add(buf, toy(hz(ch[(k + 1) % 3] + 12), 0.3), b0 + k * B + B / 2, 0.08)
            add(buf, tick(k % 2 == 0) * 0.4, b0 + k * B, 0.2)
    mel = [72, 76, 79, 76, 77, 74, 71, None, 72, 74, 76, 77, 79, None, 76, None,
           81, 79, 77, 76, 74, 77, 76, 74, 72, 76, 74, 71, 72, None, None, None]
    buf, B = _song(126, [[60, 64, 67], [53, 57, 60], [55, 59, 62], [60, 64, 67]], mel, lambda f, d: toy(f, max(d, 0.3)), 0.2, comp)
    return buf, _sfx_set(lambda f, d: toy(f, max(d, 0.3)), [72, 76, 79, 84, 88])


def musichall():
    """a grand little concert: piano chords and an organ melody"""
    def comp(buf, b0, B, ch):
        for k in range(1, 4):
            for m in ch:
                add(buf, piano(hz(m), 0.8), b0 + k * B, 0.05)
    mel = [67, 72, 76, 79, 77, 76, 74, 72, 71, 74, 77, 76, 74, None, 72, None,
           79, 77, 76, 74, 76, 77, 79, 81, 79, 76, 72, 74, 72, None, None, None]
    buf, B = _song(92, [[60, 64, 67], [57, 60, 64], [53, 57, 60], [55, 59, 62]], mel, lambda f, d: organ(f, d), 0.11, comp, pad_gain=0.12)
    return buf, _sfx_set(lambda f, d: piano(f, max(d, 0.6)), [60, 64, 67, 72, 76])


def knight():
    """a brave little fanfare: drum steps and a horn-like synth tune"""
    def comp(buf, b0, B, ch):
        add(buf, drum(80, 0.4), b0, 0.35)
        add(buf, drum(80, 0.3), b0 + 1.5 * B, 0.2)
        add(buf, drum(70, 0.4), b0 + 2 * B, 0.3)
        add(buf, synth(hz(ch[1]), 1.6, 3.0) + synth(hz(ch[2]), 1.6, 3.0), b0, 0.04)
    mel = [62, None, 62, 67, 71, None, 69, 67, 69, None, 71, 72, 74, None, None, None,
           74, None, 72, 71, 69, None, 67, 69, 71, 67, 66, 64, 67, None, None, None]
    buf, B = _song(104, [[55, 59, 62], [60, 64, 67], [52, 55, 59], [50, 54, 57]], mel, lambda f, d: flute(f, d), 0.12, comp, oct=12)
    return buf, _sfx_set(lambda f, d: synth(f, max(d, 0.4), 6.0), [67, 71, 74, 79, 83])


def wizard():
    """a mysterious spell: soft bells in a minor key over a shimmering pad"""
    def comp(buf, b0, B, ch):
        for k in range(8):
            add(buf, bell(hz(ch[k % 3] + 24), 0.6, 6.0), b0 + k * B / 2, 0.03)
    mel = [69, None, 72, 76, 75, None, 72, None, 74, 72, 71, 69, 71, None, None, None,
           76, None, 77, 79, 77, 76, 74, None, 72, 71, 69, 68, 69, None, None, None]
    buf, B = _song(80, [[57, 60, 64], [53, 57, 60], [50, 53, 57], [52, 56, 59]], mel, lambda f, d: bell(f, 1.6, 3.0), 0.14, comp, bass=False, oct=12, pad_gain=0.28, echo_d=1.0)
    return buf, _sfx_set(lambda f, d: bell(f, max(d, 0.5), 4.0), [69, 72, 76, 81, 84])


def alpine():
    """a mountain yodel waltz: oom-pah plucks and bells"""
    def comp(buf, b0, B, ch):
        for k in range(1, 4):
            add(buf, pluck(hz(ch[1 + k % 2]), 0.5, 0.4, 6.0), b0 + k * B, 0.1)
        add(buf, bell(hz(ch[0] + 24), 1.5, 3.0), b0, 0.04)
    mel = [67, 72, 76, 79, 76, 72, 74, 77, 81, 77, 74, 71, 72, None, 67, None,
           67, 72, 76, 79, 84, 79, 77, 74, 76, 72, 74, 71, 72, None, None, None]
    buf, B = _song(112, [[60, 64, 67], [55, 59, 62], [55, 59, 62], [60, 64, 67]], mel, lambda f, d: flute(f, d), 0.12, comp, oct=0)
    return buf, _sfx_set(lambda f, d: bell(f, max(d, 0.5), 5.0), [72, 76, 79, 84, 88])


def kite():
    """a breezy spring tune: plucked strings and a whistle, with soft wind"""
    def comp(buf, b0, B, ch):
        for k in range(8):
            add(buf, pluck(hz(ch[[0, 1, 2, 1][k % 4]] + 12), 0.5, 0.4, 5.0), b0 + k * B / 2, 0.07)
    mel = [74, 76, 79, None, 81, 79, 76, None, 74, 72, 74, 76, 79, None, None, None,
           83, 81, 79, 76, 79, 81, 79, 76, 74, 76, 74, 71, 72, None, None, None]
    buf, B = _song(116, [[62, 66, 69], [59, 62, 66], [55, 59, 62], [57, 61, 64]], mel, lambda f, d: flute(f, d), 0.1, comp, oct=12)
    wind = fft_filter(noise(len(buf) / SR), 300, 1500)
    t = np.arange(len(buf)) / SR
    buf += wind * (0.3 + 0.7 * np.sin(np.pi * t / 5.0) ** 2) * 0.03
    return buf, _sfx_set(lambda f, d: pluck(f, d, 0.45, 6.0), [74, 78, 81, 86, 90])


def paper():
    """a light floating tune: marimba and soft pad, high in the sky"""
    def comp(buf, b0, B, ch):
        for k in range(4):
            add(buf, marimba(hz(ch[k % 3] + 12), 0.4), b0 + k * B, 0.07)
    mel = [76, None, 79, 81, 84, None, 81, 79, 76, None, 74, 76, 79, None, None, None,
           81, None, 84, 86, 88, 86, 84, 81, 79, 81, 79, 76, 77, None, None, None]
    buf, B = _song(100, [[65, 69, 72], [62, 65, 69], [58, 62, 65], [60, 64, 67]], mel, lambda f, d: marimba(f, max(d, 0.4)), 0.15, comp, pad_gain=0.15)
    return buf, _sfx_set(lambda f, d: marimba(f, max(d, 0.3)), [65, 69, 72, 77, 81])


def thunder():
    """a bold stormy tune: low drums like far thunder and a synth melody"""
    def comp(buf, b0, B, ch):
        add(buf, drum(58, 0.8), b0, 0.4)
        add(buf, drum(52, 0.7), b0 + 2.5 * B, 0.3)
        for k in range(8):
            add(buf, synth(hz(ch[k % 3]), 0.25, 9.0), b0 + k * B / 2, 0.04)
    mel = [64, None, 67, 69, 71, None, 72, 71, 69, None, 67, 64, 66, None, None, None,
           71, None, 72, 74, 76, 74, 72, 71, 69, 67, 66, 64, 64, None, None, None]
    buf, B = _song(110, [[52, 55, 59], [48, 52, 55], [50, 54, 57], [47, 50, 54]], mel, lambda f, d: synth(f, d, 3.0), 0.1, comp, oct=12, pad_gain=0.15)
    rain = fft_filter(noise(len(buf) / SR), 2000, 8000)
    buf += rain * 0.02
    return buf, _sfx_set(lambda f, d: synth(f, max(d, 0.3), 6.0), [64, 67, 71, 76, 79])


def skywhale():
    """a slow dreamy song: deep pad like whale song and soft wind chimes"""
    def comp(buf, b0, B, ch):
        for k in range(3):
            add(buf, bell(hz(ch[(k * 2) % 3] + 24 + (0 if k < 2 else 12)), 1.2, 3.0), b0 + k * 1.3 * B, 0.035)
    mel = [72, None, None, 76, 74, None, 72, None, 69, None, None, 72, 71, None, None, None,
           72, None, None, 76, 79, None, 77, 76, 74, None, 72, 71, 72, None, None, None]
    buf, B = _song(72, [[60, 64, 67], [57, 60, 64], [53, 57, 60], [55, 59, 62]], mel, lambda f, d: flute(f, d * 1.6), 0.1, comp, bass=False, pad_gain=0.32, echo_d=1.0)
    for k in range(4):   # a soft whale call sweep
        add(buf, sweep(180, 320, 1.6, 1.0) * np.hanning(int(1.6 * SR)), k * 8 * B + 3 * B, 0.05)
    return buf, _sfx_set(lambda f, d: bell(f, max(d, 0.5), 3.5), [72, 76, 79, 84, 88])


def rocket():
    """a bouncy countdown tune: bloops and a synth bass"""
    def comp(buf, b0, B, ch):
        for k in range(8):
            add(buf, synth(hz(ch[0] - 12 + (12 if k % 2 else 0)), 0.25, 10.0), b0 + k * B / 2, 0.09)
        add(buf, tick(True) * 0.5, b0 + B, 0.2)
        add(buf, tick(True) * 0.5, b0 + 3 * B, 0.2)
    mel = [72, 72, 79, 79, 81, 81, 79, None, 77, 77, 76, 76, 74, 74, 72, None,
           79, 79, 77, 77, 76, 76, 74, None, 72, 76, 79, 84, 83, None, 84, None]
    buf, B = _song(120, [[60, 64, 67], [65, 69, 72], [60, 64, 67], [55, 59, 62]], mel, lambda f, d: synth(f, max(d, 0.25), 8.0), 0.12, comp, bass=False)
    return buf, _sfx_set(lambda f, d: bloop(f, f * 1.5, max(d, 0.15)), [72, 76, 79, 84, 88])


def crater():
    """a quiet moon-base hum: soft pad, slow bells and little beeps"""
    def comp(buf, b0, B, ch):
        add(buf, sine(hz(ch[2] + 36), 0.08) * 0.6, b0 + 3.5 * B, 0.05)
        add(buf, marimba(hz(ch[0] + 12), 0.6), b0, 0.06)
    mel = [67, None, 70, None, 72, None, 74, 72, 70, None, 67, None, 65, None, None, None,
           67, None, 70, 72, 74, None, 77, 75, 74, None, 72, 70, 67, None, None, None]
    buf, B = _song(86, [[55, 58, 62], [51, 55, 58], [53, 57, 60], [50, 53, 57]], mel, lambda f, d: bell(f, 1.4, 3.0), 0.13, comp, bass=False, oct=12, pad_gain=0.3, echo_d=1.0)
    return buf, _sfx_set(lambda f, d: bloop(f, f * 0.75, max(d, 0.12)), [67, 70, 74, 79, 82])


def blackhole():
    """the end of the universe: a huge slow pad, deep pulses and twinkles"""
    def comp(buf, b0, B, ch):
        add(buf, drum(45, 1.2), b0, 0.3)
        for k in range(4):
            add(buf, bell(hz(ch[k % 3] + 36), 0.5, 7.0), b0 + k * B + B * 0.5, 0.02)
    mel = [69, None, None, 72, 76, None, None, 74, 72, None, None, 69, 71, None, None, None,
           72, None, None, 76, 79, None, 77, None, 76, None, 74, None, 76, None, None, None]
    buf, B = _song(76, [[57, 60, 64], [53, 57, 60], [55, 59, 62], [52, 56, 59]], mel, lambda f, d: flute(f, d * 1.5), 0.08, comp, bass=False, pad_gain=0.38, echo_d=1.0)
    return buf, _sfx_set(lambda f, d: bell(f, max(d, 0.5), 3.0), [69, 72, 76, 81, 84])


REGIONS = {"reef": reef, "sunpetal": sunpetal, "grove": grove, "candy": candy, "space": space,
           "carnival": carnival, "rainy": rainy, "clockwork": clockwork, "volcano": volcano,
           "pirate": pirate, "beach": beach, "farm": farm, "tea": tea,
           "treetop": treetop, "jungle": jungle, "dino": dino, "pumpkin": pumpkin,
           "toy": toyshop, "music": musichall, "knight": knight, "wizard": wizard, "alpine": alpine, "kite": kite,
           "paper": paper, "thunder": thunder, "whale": skywhale, "rocket": rocket, "crater": crater, "blackhole": blackhole}

if __name__ == "__main__":
    web = sys.argv[sys.argv.index("--web") + 1] if "--web" in sys.argv else None
    only = sys.argv[sys.argv.index("--only") + 1].split(",") if "--only" in sys.argv else None
    for name, fn in REGIONS.items():
        m, sfx = fn()   # always run in order, so the shared random numbers (and older worlds' sounds) stay the same
        if only and name not in only:
            continue
        save(os.path.join(ROOT, name, "music.wav"), m, 0.8)
        for k, s in sfx.items():
            save(os.path.join(ROOT, name, "sfx_%s.wav" % k), s)
        print(name, "music %.1fs" % (len(m) / SR), ", ".join(sfx))
        if web:
            os.makedirs(web, exist_ok=True)
            for k in ["music"] + ["sfx_" + s for s in sfx]:
                src = os.path.join(ROOT, name, k + ".wav")
                br = "48k" if k == "music" else "64k"
                subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", src, "-ac", "1", "-b:a", br, os.path.join(web, "%s_%s.mp3" % (name, k))], check=True)
