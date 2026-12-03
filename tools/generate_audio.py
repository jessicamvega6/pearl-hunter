#!/usr/bin/env python3
"""Generate placeholder sounds and music into assets/audio/.

Deliberately simple retro placeholders: Phase 5 replaces them with real audio
under the same names, so nothing else changes. Uses only the standard library.

Usage: python3 tools/generate_audio.py
"""

import math
import random
import struct
import wave
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "assets" / "audio"
RATE = 22050


def tone(freq, seconds, volume=0.5, decay=6.0, shape="sine", end_freq=None):
    samples = []
    phase = 0.0
    n = int(seconds * RATE)
    for i in range(n):
        t = i / RATE
        f = freq if end_freq is None else freq + (end_freq - freq) * (i / n)
        phase += 2 * math.pi * f / RATE
        if shape == "square":
            v = 1.0 if math.sin(phase) >= 0 else -1.0
        elif shape == "triangle":
            v = 2 / math.pi * math.asin(math.sin(phase))
        else:
            v = math.sin(phase)
        attack = min(1.0, t / 0.005)
        samples.append(v * volume * attack * math.exp(-decay * t))
    return samples


def noise(seconds, volume=0.5, decay=8.0, smooth=0.0, seed=1):
    rng = random.Random(seed)
    samples, last = [], 0.0
    for i in range(int(seconds * RATE)):
        t = i / RATE
        last = last * smooth + rng.uniform(-1, 1) * (1 - smooth)
        samples.append(last * volume * math.exp(-decay * t))
    return samples


def mix(*tracks, offsets=None):
    offsets = offsets or [0.0] * len(tracks)
    length = max(int(o * RATE) + len(t) for t, o in zip(tracks, offsets))
    out = [0.0] * length
    for track, offset in zip(tracks, offsets):
        start = int(offset * RATE)
        for i, v in enumerate(track):
            out[start + i] += v
    return out


def save(name, samples):
    OUT.mkdir(parents=True, exist_ok=True)
    peak = max(1e-9, max(abs(s) for s in samples))
    scale = 0.9 / peak if peak > 0.9 else 1.0
    with wave.open(str(OUT / f"{name}.wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(b"".join(struct.pack("<h", int(s * scale * 32767)) for s in samples))


def note(n):
    """MIDI note number to Hz."""
    return 440.0 * 2 ** ((n - 69) / 12)


def music(bpm, bass, arp, bars=8, arp_volume=0.18, bass_volume=0.3, pad=None):
    beat = 60.0 / bpm
    length = bars * 4 * beat
    tracks, offsets = [], []
    for bar in range(bars):
        root = bass[bar % len(bass)]
        for b in range(4):
            tracks.append(tone(note(root), beat * 0.9, bass_volume, 3.0, "triangle"))
            offsets.append((bar * 4 + b) * beat)
        for s in range(8):
            tracks.append(tone(note(root + 12 + arp[s % len(arp)]), beat * 0.45, arp_volume, 8.0, "square"))
            offsets.append((bar * 4) * beat + s * beat / 2)
        if pad:
            tracks.append(tone(note(root + 24), beat * 4, pad, 0.6))
            offsets.append(bar * 4 * beat)
    out = mix(*tracks, offsets=offsets)
    return out[: int(length * RATE)]  # exactly the loop length, so it loops cleanly


def main():
    save("pearl", mix(tone(1568, 0.35, 0.4, 9), tone(2093, 0.35, 0.35, 9), offsets=[0, 0.07]))
    save("gulp", tone(520, 0.18, 0.6, 10, "sine", end_freq=140))
    save("whoosh", [s * min(1, i / (0.25 * RATE)) for i, s in enumerate(noise(0.45, 0.5, 4, 0.6))])
    save("ink_splash", mix(noise(0.4, 0.6, 9, 0.85, seed=2), tone(90, 0.3, 0.5, 12)))
    save("shimmer", mix(*[tone(f, 0.25, 0.25, 10) for f in (1760, 2093, 2637, 3136)],
                        offsets=[0, 0.05, 0.1, 0.15]))
    save("denied", mix(tone(140, 0.09, 0.5, 2, "square"), tone(120, 0.09, 0.5, 2, "square"),
                       offsets=[0, 0.14]))
    save("chomp", mix(noise(0.25, 0.7, 14, 0.3, seed=3), tone(70, 0.3, 0.6, 9, "sine", end_freq=40)))
    save("game_over", mix(*[tone(note(n), 0.42, 0.35, 3.5, "triangle", end_freq=note(n) * 0.94)
                            for n in (67, 63, 58)], offsets=[0, 0.32, 0.64]))
    save("level_complete", mix(*[tone(note(n), 0.35, 0.35, 5, "square") for n in (72, 76, 79, 84)],
                               offsets=[0, 0.12, 0.24, 0.36]))
    save("music_title", music(84, [48, 53, 55, 50], [0, 7, 12, 7], arp_volume=0.12, pad=0.08))
    save("music_level", music(120, [45, 45, 48, 43], [0, 3, 7, 12, 7, 3, 0, 7]))
    print("Wrote", ", ".join(sorted(p.name for p in OUT.glob("*.wav"))))


if __name__ == "__main__":
    main()
