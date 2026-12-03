#!/usr/bin/env python3
"""Compose Pearl Hunter's music and sound effects into assets/audio/.

A small synthesizer using only Python's standard library: plucked strings
(Karplus-Strong), marimba, FM bells, bass, warm pads, drums and a low drone,
with echo and reverb. Music loops are rendered twice and the second pass kept,
so echoes and reverb wrap around and the loop repeats seamlessly.

  music_title.wav    playful and gentle (the surface, the start of the dive)
  music_shallow.wav  playful adventure (levels 1 to 4)
  music_deep.wav     tense and mysterious (levels 5 to 10)
  + nine sound effects (see SOUND_EFFECTS)

Deterministic: the same run always writes the same files.

Usage: python3 tools/generate_audio.py           # everything
       python3 tools/generate_audio.py sfx       # only the sound effects
"""

import math
import random
import struct
import sys
import wave
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "assets" / "audio"
RATE = 32000
TAU = 2 * math.pi


# --- Basics --------------------------------------------------------------------

def hz(midi):
    return 440.0 * 2 ** ((midi - 69) / 12)


def silence(seconds):
    return [0.0] * int(seconds * RATE)


def add(dest, src, at=0.0, gain=1.0):
    start = int(at * RATE)
    end = min(len(dest), start + len(src))
    for i in range(max(0, start), end):
        dest[i] += src[i - start] * gain


def lowpass(x, cutoff):
    a = 1 - math.exp(-TAU * cutoff / RATE)
    y, out = 0.0, []
    for v in x:
        y += a * (v - y)
        out.append(y)
    return out


def highpass(x, cutoff):
    low = lowpass(x, cutoff)
    return [a - b for a, b in zip(x, low)]


def echo(x, delay, feedback, mix):
    d = int(delay * RATE)
    buf = list(x)
    for i in range(d, len(buf)):
        buf[i] += buf[i - d] * feedback
    return [a * (1 - mix) + b * mix for a, b in zip(x, buf)]


def reverb(x, size=1.0, damp=0.3, mix=0.25):
    """A small Schroeder reverb: four damped combs into two allpasses."""
    scale = RATE / 44100 * size
    combs = [int(n * scale) for n in (1116, 1188, 1277, 1356)]
    wet = [0.0] * len(x)
    for d in combs:
        buf = [0.0] * d
        idx, store = 0, 0.0
        for i, v in enumerate(x):
            out = buf[idx]
            store = out * (1 - damp) + store * damp
            buf[idx] = v + store * 0.82
            idx = (idx + 1) % d
            wet[i] += out * 0.25
    for d in (int(556 * scale), int(441 * scale)):
        buf = [0.0] * d
        idx = 0
        for i, v in enumerate(wet):
            b = buf[idx]
            out = -v + b
            buf[idx] = v + b * 0.5
            idx = (idx + 1) % d
            wet[i] = out
    return [a * (1 - mix) + b * mix for a, b in zip(x, wet)]


def envelope(n, attack, decay_rate, release=0.0):
    """Fast attack, exponential decay, optional linear release at the end."""
    out = []
    a = max(1, int(attack * RATE))
    r = int(release * RATE)
    for i in range(n):
        t = i / RATE
        e = min(1.0, i / a) * math.exp(-decay_rate * t)
        if r and i > n - r:
            e *= (n - i) / r
        out.append(e)
    return out


# --- Instruments -----------------------------------------------------------------

def pluck(midi, seconds, bright=0.5, seed=0):
    """Karplus-Strong plucked string."""
    rng = random.Random(seed + midi * 7)
    period = max(2, int(RATE / hz(midi)))
    buf = [rng.uniform(-1, 1) for _ in range(period)]
    buf = lowpass(buf, 2000 + bright * 6000)
    decay = 0.996 - (1 - bright) * 0.004
    out = []
    for i in range(int(seconds * RATE)):
        j = i % period
        v = buf[j]
        buf[j] = decay * 0.5 * (v + buf[(j + 1) % period])
        out.append(v)
    return out


def marimba(midi, seconds):
    f = hz(midi)
    out = []
    for i in range(int(seconds * RATE)):
        t = i / RATE
        att = min(1.0, t / 0.002)
        v = (math.sin(TAU * f * t) * math.exp(-5 * t)
             + 0.35 * math.sin(TAU * 4 * f * t) * math.exp(-22 * t)
             + 0.12 * math.sin(TAU * 9.9 * f * t) * math.exp(-45 * t))
        out.append(v * att)
    return out


def bell(midi, seconds, depth=2.5):
    f = hz(midi)
    out = []
    for i in range(int(seconds * RATE)):
        t = i / RATE
        index = depth * math.exp(-4 * t)
        v = math.sin(TAU * f * t + index * math.sin(TAU * f * 3.5 * t))
        out.append(v * min(1.0, t / 0.003) * math.exp(-2.6 * t))
    return out


def bass(midi, seconds, bite=0.4):
    f = hz(midi)
    out = []
    for i in range(int(seconds * RATE)):
        t = i / RATE
        ph = (f * t) % 1.0
        tri = 4 * abs(ph - 0.5) - 1
        v = 0.7 * math.sin(TAU * f * t) + bite * tri
        out.append(v * min(1.0, t / 0.004) * math.exp(-1.8 * t))
    return lowpass(out, 900)


def pad(midis, seconds, cutoff=1400, detune=0.006):
    """Warm detuned saws with slow attack and release."""
    n = int(seconds * RATE)
    out = [0.0] * n
    for m in midis:
        for d in (-detune, 0.0, detune):
            f = hz(m) * (1 + d)
            ph = random.Random(m).random()
            step = f / RATE
            for i in range(n):
                ph += step
                if ph >= 1.0:
                    ph -= 1.0
                out[i] += (2 * ph - 1) / (3 * len(midis))
    env = []
    att, rel = 0.35 * RATE, 0.6 * RATE
    for i in range(n):
        env.append(min(1.0, i / att, (n - i) / rel))
    return lowpass([a * b for a, b in zip(out, env)], cutoff)


def kick(seconds=0.35, low=46, high=130):
    out = []
    ph = 0.0
    for i in range(int(seconds * RATE)):
        t = i / RATE
        f = low + (high - low) * math.exp(-30 * t)
        ph += TAU * f / RATE
        out.append(math.sin(ph) * math.exp(-9 * t))
    return out


def snare(seconds=0.22, seed=3):
    rng = random.Random(seed)
    noise = [rng.uniform(-1, 1) for _ in range(int(seconds * RATE))]
    noise = highpass(noise, 1200)
    out = []
    for i, v in enumerate(noise):
        t = i / RATE
        out.append(0.8 * v * math.exp(-20 * t) + 0.5 * math.sin(TAU * 190 * t) * math.exp(-30 * t))
    return out


def hat(seconds=0.06, seed=5, tone=7000):
    rng = random.Random(seed)
    noise = highpass([rng.uniform(-1, 1) for _ in range(int(seconds * RATE))], tone)
    return [v * math.exp(-70 * i / RATE) for i, v in enumerate(noise)]


def shaker(seconds=0.09, seed=9):
    rng = random.Random(seed)
    noise = highpass(lowpass([rng.uniform(-1, 1) for _ in range(int(seconds * RATE))], 9000), 3500)
    n = len(noise)
    return [v * math.sin(math.pi * i / n) for i, v in enumerate(noise)]


def drone(midi, seconds, wobble=0.07):
    """A low, slowly breathing saw-and-sine drone."""
    f = hz(midi)
    n = int(seconds * RATE)
    raw, ph = [], 0.0
    for i in range(n):
        t = i / RATE
        ph = (ph + f / RATE) % 1.0
        raw.append(0.5 * (2 * ph - 1) + 0.6 * math.sin(TAU * f * t))
    # Sweep the filter slowly so it breathes.
    out, y = [], 0.0
    for i, v in enumerate(raw):
        t = i / RATE
        cutoff = 220 + 260 * (0.5 + 0.5 * math.sin(TAU * wobble * t))
        a = 1 - math.exp(-TAU * cutoff / RATE)
        y += a * (v - y)
        out.append(y)
    return out


def noise_burst(seconds, cutoff, seed=1, decay=10.0):
    rng = random.Random(seed)
    return [v * math.exp(-decay * i / RATE) for i, v in
            enumerate(lowpass([rng.uniform(-1, 1) for _ in range(int(seconds * RATE))], cutoff))]


def sweep_tone(f0, f1, seconds, decay=6.0, shape="sine"):
    out, ph = [], 0.0
    n = int(seconds * RATE)
    for i in range(n):
        t = i / RATE
        f = f0 * (f1 / f0) ** (i / n)
        ph += f / RATE
        v = math.sin(TAU * ph) if shape == "sine" else 2 * (ph % 1.0) - 1
        out.append(v * min(1.0, t / 0.004) * math.exp(-decay * t))
    return out


# --- Output and checks ---------------------------------------------------------------

def finish(x, peak=0.89, loop=False):
    """Set the peak level (about -1 dBFS). Loops lose any DC offset; one-shot
    sounds get a tiny fade in and out so they never start or end on a click."""
    if loop:
        mean = sum(x) / max(1, len(x))
        x = [v - mean for v in x]
    else:
        fade_in, fade_out = int(0.002 * RATE), int(0.03 * RATE)
        n = len(x)
        x = [v * min(1.0, i / fade_in, (n - 1 - i) / fade_out) for i, v in enumerate(x)]
    top = max(1e-9, max(abs(v) for v in x))
    return [v * peak / top for v in x]


def save(name, x):
    OUT.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUT / f"{name}.wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, v)) * 32767)) for v in x))
    rms = math.sqrt(sum(v * v for v in x) / len(x))
    peak = max(abs(v) for v in x)
    seam = abs(x[-1] - x[0])  # loops: end-to-start jump; one-shots: should be ~0
    print(f"  {name:16s} {len(x) / RATE:5.2f}s  peak {20 * math.log10(peak):6.1f} dB  "
          f"rms {20 * math.log10(max(rms, 1e-9)):6.1f} dB  edge jump {seam:.3f}")


# --- Music ---------------------------------------------------------------------------

CHORDS = {
    "C": [60, 64, 67], "Am": [57, 60, 64], "F": [53, 57, 60], "G": [55, 59, 62],
    "Dm": [50, 53, 57], "Bb": [46, 50, 53], "Gm": [55, 58, 62], "A": [57, 61, 64],
    "Eb": [51, 55, 58],
}
ROOTS = {"C": 36, "Am": 33, "F": 41, "G": 43, "Dm": 38, "Bb": 34, "Gm": 43, "A": 33, "Eb": 39}


def render_loop(bpm, bars, compose, master):
    """Compose two passes, apply `master` effects, keep the second pass."""
    beat = 60.0 / bpm
    loop = bars * 4 * beat
    buf = silence(loop * 2 + 4)
    for p in range(2):
        compose(buf, p * loop, beat)
    buf = master(buf)
    n = int(loop * RATE)
    return finish(buf[n:2 * n], loop=True)


def title_music():
    """Playful and gentle, C major, 96 bpm: marimba tune over plucked arpeggios."""
    chords = ["C", "Am", "F", "G", "C", "Am", "Dm", "G"] * 2
    melody = [(0, 76, 1), (1, 79, 1), (2, 81, 1), (3, 79, 1), (4, 76, 2), (6, 72, 1), (7, 74, 1),
              (8, 77, 1), (9, 81, 1), (10, 84, 1), (11, 81, 1), (12, 79, 3),
              (16, 76, 1), (17, 79, 1), (18, 84, 1), (19, 83, 1), (20, 81, 2), (22, 79, 1), (23, 76, 1),
              (24, 77, 1), (25, 76, 1), (26, 74, 1), (27, 77, 1), (28, 74, 2), (30, 71, 1), (31, 67, 1)]

    def compose(buf, start, beat):
        for bar, name in enumerate(chords):
            t0 = start + bar * 4 * beat
            add(buf, pad(CHORDS[name], 4 * beat + 0.6, 1100), t0, 0.16)
            add(buf, bass(ROOTS[name], 1.6 * beat), t0, 0.5)
            add(buf, bass(ROOTS[name] + 7, 1.2 * beat), t0 + 2 * beat, 0.35)
            notes = CHORDS[name]
            for s, m in enumerate([notes[0], notes[1], notes[2], notes[1]] * 2):
                add(buf, pluck(m + 12, 0.7, 0.35, seed=bar), t0 + s * beat / 2, 0.13)
            for s in range(8):
                add(buf, shaker(), t0 + s * beat / 2, 0.05 if s % 2 else 0.08)
        for rep in range(2):
            for b, m, length in melody:
                at = start + (rep * 32 + b) * beat
                add(buf, marimba(m, length * beat + 0.5), at, 0.42)
                if rep == 1:
                    add(buf, bell(m + 12, 1.2), at, 0.06)

    return render_loop(96, 16, compose, lambda b: reverb(b, 1.1, 0.35, 0.22))


def shallow_music():
    """Playful adventure, F major, 124 bpm: plucky tune, walking bass, light drums."""
    chords = ["F", "Dm", "Bb", "C", "F", "Dm", "Gm", "C"] * 3
    melody = [(0, 72, .5), (.5, 77, .5), (1, 81, 1), (2, 79, .5), (2.5, 77, .5), (3, 72, 1),
              (4, 74, .5), (4.5, 77, .5), (5, 81, 1), (6, 77, 2),
              (8, 74, .5), (8.5, 77, .5), (9, 82, 1), (10, 81, .5), (10.5, 79, .5), (11, 77, 1),
              (12, 76, 1), (13, 79, 1), (14, 84, 2),
              (16, 81, .5), (16.5, 81, .5), (17, 84, 1), (18, 81, .5), (18.5, 79, .5), (19, 77, 1),
              (20, 77, .5), (20.5, 76, .5), (21, 74, 1), (22, 69, 2),
              (24, 70, .5), (24.5, 74, .5), (25, 79, 1), (26, 77, .5), (26.5, 76, .5), (27, 74, 1),
              (28, 76, 1), (29, 79, 1), (30, 72, 2)]

    def compose(buf, start, beat):
        for bar, name in enumerate(chords):
            t0 = start + bar * 4 * beat
            notes = CHORDS[name]
            root = ROOTS[name]
            # Walking bass: root, third, fifth, then a step toward the next chord.
            for q, m in enumerate([root, root + (notes[1] - notes[0]), root + 7, root + 5]):
                add(buf, bass(m, 0.9 * beat, 0.55), t0 + q * beat, 0.5)
            # Drums.
            for q in range(4):
                add(buf, kick(0.3), t0 + q * beat, 0.55 if q in (0, 2) else 0.0)
                if q in (1, 3):
                    add(buf, snare(), t0 + q * beat, 0.32)
            for s in range(8):
                add(buf, hat(), t0 + s * beat / 2, 0.12 if s % 2 else 0.18)
            # Bouncy offbeat chord plucks.
            for s in (1, 3, 5, 7):
                for m in notes:
                    add(buf, pluck(m + 12, 0.35, 0.6, seed=s), t0 + s * beat / 2, 0.07)
            add(buf, pad(notes, 4 * beat + 0.4, 900), t0, 0.08)
        # The tune joins on the second and third times round.
        for rep in (1, 2):
            for b, m, length in melody:
                at = start + (rep * 32 + b) * beat
                add(buf, pluck(m, length * beat + 0.4, 0.75, seed=int(b * 2)), at, 0.36)
                add(buf, marimba(m, length * beat + 0.3), at, 0.18 if rep == 2 else 0.0)

    return render_loop(124, 24, compose, lambda b: reverb(b, 0.8, 0.4, 0.15))


def deep_music():
    """Tense and mysterious, D minor, 84 bpm: low drone, heartbeat, echoing plucks."""
    chords = ["Dm", "Bb", "Gm", "A", "Dm", "Bb", "Eb", "A"] * 2
    motif = [(0, 74, 1), (1.5, 77, .5), (2, 76, 1.5), (4, 74, 1), (6, 70, 2),
             (8, 67, 1), (9.5, 70, .5), (10, 74, 1), (11, 75, 1), (12, 73, 2), (14, 76, 2),
             (16, 81, 1), (17.5, 77, .5), (18, 76, 1.5), (20, 74, 1), (22, 82, 2),
             (24, 79, 1), (25.5, 82, .5), (26, 81, 2), (28, 73, 1), (29, 76, 1), (30, 79, 2)]

    def compose(buf, start, beat):
        loop = 16 * 4 * beat
        add(buf, drone(26, loop + 0.5), start, 0.55)          # D1 drone, all the way through
        add(buf, drone(38, loop + 0.5, 0.045), start, 0.18)   # an octave up, breathing slower
        for bar, name in enumerate(chords):
            t0 = start + bar * 4 * beat
            add(buf, pad(CHORDS[name], 4 * beat + 0.8, 700, 0.009), t0, 0.11)
            # Heartbeat: two low thumps.
            add(buf, kick(0.4, 38, 90), t0, 0.6)
            add(buf, kick(0.4, 38, 90), t0 + 0.28 * beat, 0.42)
            for s in range(8):
                add(buf, hat(0.03, seed=s, tone=8500), t0 + s * beat / 2, 0.05 if s % 2 else 0.08)
            if bar % 2 == 0:
                # A cold bell with a tritone above it, now and then.
                add(buf, bell(CHORDS[name][0] + 24, 2.5, 3.5), t0, 0.07)
                add(buf, bell(CHORDS[name][0] + 30, 2.0, 3.0), t0 + 2.5 * beat, 0.035)
        for rep in range(2):
            for b, m, length in motif:
                at = start + (rep * 32 + b) * beat
                add(buf, pluck(m - 12, length * beat + 1.0, 0.4, seed=int(b)), at, 0.34)

    def master(b):
        return reverb(echo(b, 60 / 84 * 0.75, 0.38, 0.35), 1.4, 0.45, 0.3)

    return render_loop(84, 16, compose, master)


# --- Sound effects -------------------------------------------------------------------

def sfx_pearl():
    x = silence(0.9)
    add(x, bell(88, 0.9, 1.6), 0, 0.5)          # E6
    add(x, bell(95, 0.8, 1.2), 0.06, 0.32)      # B6
    add(x, marimba(100, 0.4), 0.0, 0.18)        # a bright tick on top
    return finish(reverb(x, 0.6, 0.3, 0.25))


def sfx_gulp():
    x = silence(0.3)
    add(x, sweep_tone(340, 120, 0.2, 14), 0, 0.8)
    add(x, sweep_tone(700, 380, 0.07, 30), 0.13, 0.35)   # a small bubble after
    return finish(lowpass(x, 2500))


def sfx_whoosh():
    rng = random.Random(4)
    n = int(0.55 * RATE)
    raw = [rng.uniform(-1, 1) for _ in range(n)]
    out, y = [], 0.0
    for i, v in enumerate(raw):
        t = i / n
        cutoff = 300 + 3200 * math.sin(math.pi * min(1.0, t * 1.4)) ** 2
        a = 1 - math.exp(-TAU * cutoff / RATE)
        y += a * (v - y)
        out.append(y * math.sin(math.pi * t) ** 1.5)
    return finish(highpass(out, 180))


def sfx_ink_splash():
    x = silence(0.6)
    add(x, noise_burst(0.35, 1400, 2, 12), 0, 0.7)        # the squirt
    add(x, sweep_tone(220, 70, 0.3, 10), 0, 0.6)          # a dull bloop
    for k, f in enumerate((900, 1300, 700)):              # a few bubbles
        add(x, sweep_tone(f, f * 1.8, 0.06, 25), 0.18 + k * 0.08, 0.18)
    return finish(reverb(x, 0.5, 0.5, 0.15))


def sfx_shimmer():
    x = silence(1.1)
    for k, m in enumerate((84, 88, 91, 96)):              # C6 E6 G6 C7, rising
        add(x, bell(m, 0.7, 1.4), k * 0.06, 0.32)
    add(x, highpass(noise_burst(0.5, 12000, 6, 6), 6000), 0, 0.05)  # a fizz of sparkle
    return finish(reverb(x, 0.9, 0.3, 0.35))


def sfx_denied():
    x = silence(0.4)
    add(x, lowpass(pluck(50, 0.12, 0.2, 1), 600), 0, 0.9)     # two muted "uh-uh" thunks
    add(x, lowpass(pluck(48, 0.14, 0.2, 2), 600), 0.15, 0.9)
    return finish(x)


def sfx_chomp():
    x = silence(0.4)
    add(x, highpass(noise_burst(0.05, 6000, 8, 60), 1500), 0, 0.7)    # teeth click
    add(x, sweep_tone(120, 45, 0.3, 11), 0.01, 0.9)                     # thud
    add(x, noise_burst(0.12, 2200, 9, 25), 0.06, 0.45)                 # crunch
    add(x, noise_burst(0.1, 1800, 10, 30), 0.14, 0.3)
    return finish(lowpass(x, 5000))


def sfx_level_complete():
    x = silence(1.8)
    for k, m in enumerate((72, 76, 79, 84)):              # C E G C, up
        add(x, marimba(m, 0.6), k * 0.11, 0.45)
        add(x, pluck(m, 0.6, 0.8, k), k * 0.11, 0.25)
    for m in (72, 76, 79, 84, 88):                        # and a ringing chord
        add(x, bell(m + 12, 1.3, 1.5), 0.48, 0.09)
    add(x, pad([60, 64, 67, 72], 1.3, 2200), 0.44, 0.25)
    return finish(reverb(x, 1.0, 0.3, 0.3))


def sfx_game_over():
    """A muted-trombone "wah-wah": three falling notes, then a long wobbling one."""
    x = silence(2.4)
    for k, (m, length) in enumerate(((67, 0.38), (66, 0.38), (65, 0.38), (64, 1.2))):
        f0 = hz(m)
        n = int(length * RATE)
        out, ph, y = [], 0.0, 0.0
        for i in range(n):
            t = i / RATE
            vib = 1 + (0.012 * math.sin(TAU * 5.5 * t) if k == 3 else 0.0)
            ph = (ph + f0 * vib / RATE) % 1.0
            saw = 2 * ph - 1
            wah = 400 + 1100 * (0.5 - 0.5 * math.cos(TAU * min(t / 0.3, 1.0) * 0.5))
            if k == 3:
                wah = 400 + 900 * (0.5 + 0.5 * math.sin(TAU * 3.0 * t))
            a = 1 - math.exp(-TAU * wah / RATE)
            y += a * (saw - y)
            env = min(1.0, t / 0.03, (n - i) / (0.08 * RATE))
            out.append(y * env)
        add(x, out, k * 0.4, 0.8)
    return finish(reverb(x, 0.7, 0.4, 0.15))


SOUND_EFFECTS = {
    "pearl": sfx_pearl, "gulp": sfx_gulp, "whoosh": sfx_whoosh, "ink_splash": sfx_ink_splash,
    "shimmer": sfx_shimmer, "denied": sfx_denied, "chomp": sfx_chomp,
    "level_complete": sfx_level_complete, "game_over": sfx_game_over,
}
MUSIC = {"music_title": title_music, "music_shallow": shallow_music, "music_deep": deep_music}


def main():
    only_sfx = "sfx" in sys.argv[1:]
    print("Sound effects:")
    for name, make in SOUND_EFFECTS.items():
        save(name, make())
    if not only_sfx:
        print("Music (takes a minute or two):")
        for name, make in MUSIC.items():
            save(name, make())


if __name__ == "__main__":
    main()
