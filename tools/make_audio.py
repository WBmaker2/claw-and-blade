#!/usr/bin/env python3
"""Generate the Royal Banquet prototype's tiny original sound set.

Everything is synthesized here (CC0, no external samples):
UI clicks, food placement, a success arpeggio, a gentle fail cadence, a
service bell, a page turn and a 24-second lute-like music loop.

Run:
    python3 tools/make_audio.py
"""

from __future__ import annotations

import math
import wave
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "royal-banquet" / "audio"
SR = 44100


def envelope(n: int, attack: float, decay: float, power: float = 2.0) -> np.ndarray:
    a = max(1, int(SR * attack))
    d = max(1, int(SR * decay))
    env = np.ones(n, dtype=np.float64)
    if a < n:
        env[:a] = np.linspace(0.0, 1.0, a) ** 0.6
    if d < n:
        tail = np.linspace(1.0, 0.0, n - d) ** power
        env[d:] *= tail
    return env


def sine(freq: float, seconds: float, amp: float = 1.0) -> np.ndarray:
    n = int(SR * seconds)
    t = np.arange(n) / SR
    return amp * np.sin(2 * math.pi * freq * t)


def write_wav(name: str, samples: np.ndarray, peak: float = 0.7) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    samples = np.asarray(samples, dtype=np.float64)
    max_abs = float(np.max(np.abs(samples))) if samples.size else 0.0
    if max_abs > 0:
        samples = samples / max_abs * peak
    pcm = np.clip(samples * 32767.0, -32768, 32767).astype("<i2")
    path = OUT / name
    with wave.open(str(path), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(SR)
        f.writeframes(pcm.tobytes())
    print(f"wrote {path.relative_to(ROOT)} ({len(pcm) / SR:.2f}s)")


def ui_click() -> np.ndarray:
    n = int(SR * 0.07)
    t = np.arange(n) / SR
    body = np.sin(2 * math.pi * 760 * t) * np.exp(-t * 55)
    tick = np.random.default_rng(7).normal(0, 1, n) * np.exp(-t * 300) * 0.18
    return body + tick


def pop(f0: float, f1: float, seconds: float = 0.14) -> np.ndarray:
    n = int(SR * seconds)
    t = np.arange(n) / SR
    freq = np.linspace(f0, f1, n)
    phase = np.cumsum(2 * math.pi * freq / SR)
    return np.sin(phase) * np.exp(-t * 22) * envelope(n, 0.002, seconds * 0.95, 1.4)


def arpeggio(notes: list[float], step: float = 0.16, decay: float = 0.9) -> np.ndarray:
    total = int(SR * (step * len(notes) + decay))
    out = np.zeros(total, dtype=np.float64)
    for i, freq in enumerate(notes):
        start = int(SR * step * i)
        voice = sine(freq, decay) * envelope(int(SR * decay), 0.005, decay * 0.98, 2.2)
        out[start : start + len(voice)] += voice[: max(0, total - start)] * 0.55
        out[start : start + len(voice)] += (
            sine(freq * 2, decay) * envelope(int(SR * decay), 0.005, decay * 0.98, 3.0) * 0.12
        )[: max(0, total - start)]
    return out


def bell() -> np.ndarray:
    seconds = 1.6
    n = int(SR * seconds)
    t = np.arange(n) / SR
    partials = [(1.0, 0.55), (2.01, 0.22), (2.76, 0.14), (5.4, 0.07), (8.9, 0.03)]
    out = np.zeros(n, dtype=np.float64)
    for mult, amp in partials:
        out += amp * np.sin(2 * math.pi * 660 * mult * t) * np.exp(-t * (2.6 + mult * 0.8))
    strike = np.random.default_rng(3).normal(0, 1, n) * np.exp(-t * 90) * 0.12
    return out + strike


def page() -> np.ndarray:
    seconds = 0.3
    n = int(SR * seconds)
    rng = np.random.default_rng(11)
    noise = rng.normal(0, 1, n)
    # cheap one-pole low-pass to make it a soft paper whoosh
    filtered = np.zeros(n)
    prev = 0.0
    for i in range(n):
        prev = prev * 0.92 + noise[i] * 0.08
        filtered[i] = prev
    env = envelope(n, 0.03, seconds * 0.9, 1.8)
    return filtered * env


def pluck(freq: float, seconds: float, rng: np.random.Generator) -> np.ndarray:
    """Karplus-Strong plucked string, close enough to a small lute."""
    n = int(SR * seconds)
    period = max(2, int(SR / freq))
    buf = rng.uniform(-1.0, 1.0, period)
    out = np.zeros(n, dtype=np.float64)
    idx = 0
    for i in range(n):
        out[i] = buf[idx]
        nxt = (buf[idx] + buf[(idx + 1) % period]) * 0.5 * 0.996
        buf[idx] = nxt
        idx = (idx + 1) % period
    return out * envelope(n, 0.004, seconds * 0.95, 2.0)


def music_loop() -> np.ndarray:
    bpm = 80.0
    beat = 60.0 / bpm
    bars = 8
    total = int(SR * beat * 4 * bars)
    out = np.zeros(total + SR, dtype=np.float64)
    rng = np.random.default_rng(42)

    # A minor / Dorian-ish court dance: Am, F, C, G, Am, F, Dm, E
    chords = [
        [220.00, 261.63, 329.63],
        [174.61, 220.00, 261.63],
        [130.81, 164.81, 196.00],
        [196.00, 246.94, 293.66],
        [220.00, 261.63, 329.63],
        [174.61, 220.00, 261.63],
        [146.83, 174.61, 220.00],
        [164.81, 207.65, 246.94],
    ]
    melody = [
        440.00, 523.25, 493.88, 440.00,
        349.23, 440.00, 392.00, 349.23,
        329.63, 392.00, 440.00, 392.00,
        329.63, 293.66, 329.63, 392.00,
        440.00, 523.25, 659.25, 587.33,
        523.25, 440.00, 392.00, 349.23,
        293.66, 349.23, 440.00, 523.25,
        493.88, 440.00, 392.00, 329.63,
    ]

    def add(sig: np.ndarray, at: float, amp: float = 1.0) -> None:
        start = int(SR * at)
        end = min(len(out), start + len(sig))
        out[start:end] += sig[: end - start] * amp

    for bar in range(bars):
        chord = chords[bar % len(chords)]
        bar_start = bar * beat * 4
        # soft drone on the root
        root = chord[0] / 2
        add(sine(root, beat * 4) * envelope(int(SR * beat * 4), 0.4, beat * 4, 1.2), bar_start, 0.10)
        # arpeggio, eight notes per bar
        pattern = [0, 1, 2, 1, 0, 2, 1, 2]
        for step in range(8):
            note = chord[pattern[step]] * (2 if step in (3, 7) else 1)
            add(pluck(note, 0.65, rng), bar_start + step * beat * 0.5, 0.16)
        # melody, two notes per bar
        add(pluck(melody[(bar * 2) % len(melody)], 1.0, rng), bar_start + beat * 0.0, 0.20)
        add(pluck(melody[(bar * 2 + 1) % len(melody)], 1.0, rng), bar_start + beat * 2.0, 0.18)

    # Fold the tail back onto the start so the loop has no click.
    loop = out[:total].copy()
    tail = out[total:]
    loop[: len(tail)] += tail
    # gentle fade at the very edges (2 ms) only to avoid DC clicks
    edge = int(SR * 0.002)
    loop[:edge] *= np.linspace(0.0, 1.0, edge)
    loop[-edge:] *= np.linspace(1.0, 0.0, edge)
    return loop


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    write_wav("click.wav", ui_click(), 0.45)
    write_wav("add.wav", pop(440, 720), 0.55)
    write_wav("remove.wav", pop(420, 260), 0.45)
    write_wav("success.wav", arpeggio([523.25, 659.25, 783.99, 1046.50], 0.13, 0.9), 0.6)
    write_wav("fail.wav", arpeggio([392.00, 329.63, 261.63], 0.18, 0.7), 0.5)
    write_wav("bell.wav", bell(), 0.55)
    write_wav("page.wav", page(), 0.35)
    write_wav("music_loop.wav", music_loop(), 0.42)


if __name__ == "__main__":
    main()
