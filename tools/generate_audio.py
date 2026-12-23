#!/usr/bin/env python3
"""
Synthesize crisp, warm, royalty-free original WAV sound effects for Fırın Muhafızları.
Outputs compact 22050Hz 16-bit mono WAV files into assets/audio/.
"""

import math
import os
import random
import struct
import wave

OUT_DIR = "/home/antigravity/firin_muhafizlari/assets/audio"
os.makedirs(OUT_DIR, exist_ok=True)
SR = 22050


def save_wav(filename: str, samples: list[float]) -> None:
    path = os.path.join(OUT_DIR, filename)
    peak = max((abs(s) for s in samples), default=1.0)
    scale = 0.85 / peak if peak > 0.85 else 1.0
    with wave.open(path, "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        raw = bytearray()
        for s in samples:
            val = max(-1.0, min(1.0, s * scale))
            raw += struct.pack("<h", int(val * 32767))
        wf.writeframes(bytes(raw))


def synth_collect() -> list[float]:
    """Sparkling two-note golden chime for collecting Golden Yeast."""
    dur = 0.24
    n = int(SR * dur)
    out = []
    for i in range(n):
        t = i / SR
        f1 = 784.0 if t < 0.085 else 1174.66  # G5 -> D6
        env = math.exp(-t * 14.0) * (1.0 - math.exp(-t * 180.0))
        sig = (
            0.65 * math.sin(2 * math.pi * f1 * t)
            + 0.25 * math.sin(2 * math.pi * f1 * 2.0 * t)
            + 0.10 * math.sin(2 * math.pi * f1 * 3.0 * t)
        )
        out.append(sig * env * 0.7)
    return out


def synth_place() -> list[float]:
    """Cozy wooden tabletop thump + dough pat when placing a defender."""
    dur = 0.16
    n = int(SR * dur)
    rng = random.Random(7)
    out = []
    for i in range(n):
        t = i / SR
        freq = 220.0 * math.exp(-t * 18.0) + 75.0
        env = math.exp(-t * 26.0)
        wood = math.sin(2 * math.pi * freq * t)
        pat = (rng.random() * 2 - 1) * math.exp(-t * 55.0) * 0.35
        out.append((wood * 0.75 + pat) * env * 0.8)
    return out


def synth_shoot() -> list[float]:
    """Snappy light pastry pop when launching a cookie or pretzel shot."""
    dur = 0.11
    n = int(SR * dur)
    rng = random.Random(11)
    out = []
    for i in range(n):
        t = i / SR
        freq = 560.0 * math.exp(-t * 28.0) + 140.0
        env = math.exp(-t * 34.0) * (1.0 - math.exp(-t * 320.0))
        pop = math.sin(2 * math.pi * freq * t)
        snap = (rng.random() * 2 - 1) * math.exp(-t * 95.0) * 0.25
        out.append((pop * 0.7 + snap) * env * 0.65)
    return out


def synth_frost() -> list[float]:
    """Crystalline mint glaze chime for Mint Macaron shots."""
    dur = 0.18
    n = int(SR * dur)
    out = []
    for i in range(n):
        t = i / SR
        env = math.exp(-t * 18.0) * (1.0 - math.exp(-t * 220.0))
        sig = (
            0.5 * math.sin(2 * math.pi * 1318.5 * t)
            + 0.3 * math.sin(2 * math.pi * 1760.0 * t)
            + 0.2 * math.sin(2 * math.pi * 2637.0 * t)
        )
        out.append(sig * env * 0.55)
    return out


def synth_hit() -> list[float]:
    """Crisp crumb crunch impact."""
    dur = 0.09
    n = int(SR * dur)
    rng = random.Random(42)
    out = []
    prev = 0.0
    for i in range(n):
        t = i / SR
        env = math.exp(-t * 42.0)
        noise = rng.random() * 2 - 1
        filtered = 0.55 * noise + 0.45 * prev
        prev = filtered
        thud = math.sin(2 * math.pi * (160.0 - 700.0 * t) * t) * 0.5
        out.append((filtered * 0.65 + thud) * env * 0.6)
    return out


def synth_boom() -> list[float]:
    """Warm spiced Cinnamon Bomb explosion with bass boom + sparkle tail."""
    dur = 0.52
    n = int(SR * dur)
    rng = random.Random(99)
    out = []
    lp = 0.0
    for i in range(n):
        t = i / SR
        env = math.exp(-t * 6.5)
        sub = math.sin(2 * math.pi * (120.0 * math.exp(-t * 5.0) + 38.0) * t)
        noise = rng.random() * 2 - 1
        lp = 0.25 * noise + 0.75 * lp
        sparkle = math.sin(2 * math.pi * 1046.5 * t) * math.exp(-max(0.0, t - 0.06) * 14.0) * 0.18
        out.append((sub * 0.65 + lp * 0.75 + sparkle) * env * 0.85)
    return out


def synth_overdrive() -> list[float]:
    """Radiant ascending golden arpeggio for Altın Kızartma (Golden Overdrive)."""
    notes = [523.25, 659.25, 783.99, 1046.50, 1318.51]
    step = 0.075
    dur = step * len(notes) + 0.25
    n = int(SR * dur)
    out = [0.0] * n
    for idx, freq in enumerate(notes):
        start = int(idx * step * SR)
        for i in range(start, n):
            t = (i - start) / SR
            env = math.exp(-t * 8.0) * (1.0 - math.exp(-t * 200.0))
            out[i] += (
                0.55 * math.sin(2 * math.pi * freq * t)
                + 0.22 * math.sin(2 * math.pi * freq * 2.0 * t)
            ) * env * 0.45
    return out


def synth_wave() -> list[float]:
    """Bakery service bell + warm dramatic oven rumble for Big Wave announcement."""
    dur = 0.65
    n = int(SR * dur)
    out = []
    for i in range(n):
        t = i / SR
        bell_env = math.exp(-t * 5.2) * (1.0 - math.exp(-t * 300.0))
        bell = (
            0.55 * math.sin(2 * math.pi * 987.77 * t)
            + 0.25 * math.sin(2 * math.pi * 1975.5 * t)
            + 0.12 * math.sin(2 * math.pi * 2960.0 * t)
        ) * bell_env
        rumble_env = math.sin(min(1.0, t / 0.15) * math.pi / 2) * math.exp(-t * 3.0)
        rumble = 0.4 * math.sin(2 * math.pi * 110.0 * t) * rumble_env
        out.append((bell * 0.6 + rumble) * 0.8)
    return out


def synth_rolling_pin() -> list[float]:
    """Fast rolling wooden rumble for Rolling Pin column sweep."""
    dur = 0.48
    n = int(SR * dur)
    rng = random.Random(77)
    out = []
    lp = 0.0
    for i in range(n):
        t = i / SR
        env = math.sin(min(1.0, t / 0.06) * math.pi / 2) * math.exp(-t * 3.6)
        wobble = 0.65 + 0.35 * math.sin(2 * math.pi * 22.0 * t)
        noise = rng.random() * 2 - 1
        lp = 0.22 * noise + 0.78 * lp
        wood = math.sin(2 * math.pi * (140.0 + 40.0 * math.sin(2 * math.pi * 14.0 * t)) * t)
        out.append((lp * 0.65 + wood * 0.35) * wobble * env * 0.8)
    return out


def synth_win() -> list[float]:
    """Cheerful warm victory fanfare."""
    notes = [(523.25, 0.0), (659.25, 0.11), (783.99, 0.22), (1046.50, 0.34)]
    dur = 0.85
    n = int(SR * dur)
    out = [0.0] * n
    for freq, start_s in notes:
        s_idx = int(start_s * SR)
        for i in range(s_idx, n):
            t = (i - s_idx) / SR
            env = math.exp(-t * 4.5) * (1.0 - math.exp(-t * 180.0))
            out[i] += (
                0.6 * math.sin(2 * math.pi * freq * t)
                + 0.25 * math.sin(2 * math.pi * freq * 2.0 * t)
            ) * env * 0.42
    return out


def synth_lose() -> list[float]:
    """Comical descending burnt-toast trombone motif."""
    notes = [(392.0, 0.0), (369.99, 0.16), (349.23, 0.32), (293.66, 0.48)]
    dur = 0.92
    n = int(SR * dur)
    out = [0.0] * n
    for freq, start_s in notes:
        s_idx = int(start_s * SR)
        for i in range(s_idx, n):
            t = (i - s_idx) / SR
            env = math.exp(-t * 4.2) * (1.0 - math.exp(-t * 120.0))
            f = freq * (1.0 - 0.04 * min(1.0, t * 2.0))
            out[i] += (
                0.55 * math.sin(2 * math.pi * f * t)
                + 0.30 * math.sin(2 * math.pi * f * 2.0 * t)
                + 0.10 * math.sin(2 * math.pi * f * 3.0 * t)
            ) * env * 0.45
    return out


def main() -> None:
    generators = {
        "sfx_collect.wav": synth_collect,
        "sfx_place.wav": synth_place,
        "sfx_shoot.wav": synth_shoot,
        "sfx_frost.wav": synth_frost,
        "sfx_hit.wav": synth_hit,
        "sfx_boom.wav": synth_boom,
        "sfx_overdrive.wav": synth_overdrive,
        "sfx_wave.wav": synth_wave,
        "sfx_rolling_pin.wav": synth_rolling_pin,
        "sfx_win.wav": synth_win,
        "sfx_lose.wav": synth_lose,
    }
    for fname, fn in generators.items():
        save_wav(fname, fn())
        print(f"Synthesized {fname}")


if __name__ == "__main__":
    main()
