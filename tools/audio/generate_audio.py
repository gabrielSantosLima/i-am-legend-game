"""Generate the game's sound effects and loopable music as mono 16-bit WAV.

Everything is synthesized here, so the files carry no third-party license.
Run from the project root: python tools/audio/generate_audio.py
"""

import math
import random
import struct
import wave
from pathlib import Path

RATE = 22050
OUT_DIR = Path("assets/audio")
AMPLITUDE = 0.35


def write_wav(name: str, samples: list[float]) -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    frames = b"".join(
        struct.pack("<h", int(max(-1.0, min(1.0, s)) * 32767)) for s in samples
    )
    with wave.open(str(OUT_DIR / f"{name}.wav"), "wb") as handle:
        handle.setnchannels(1)
        handle.setsampwidth(2)
        handle.setframerate(RATE)
        handle.writeframes(frames)


def envelope(index: int, total: int, attack: float = 0.01) -> float:
    t = index / RATE
    release = max(total / RATE - t, 0.0)
    return min(t / attack, 1.0) * min(release / 0.2, 1.0)


def sweep(start: float, end: float, seconds: float, decay: float) -> list[float]:
    count = int(seconds * RATE)
    phase = 0.0
    samples = []
    for i in range(count):
        frequency = start + (end - start) * i / count
        phase += 2 * math.pi * frequency / RATE
        fade = math.exp(-decay * i / count)
        samples.append(AMPLITUDE * fade * math.sin(phase) * envelope(i, count))
    return samples


def thud(seconds: float) -> list[float]:
    count = int(seconds * RATE)
    random.seed(7)
    samples = []
    for i in range(count):
        fade = math.exp(-14.0 * i / count)
        body = math.sin(2 * math.pi * 170.0 * i / RATE)
        noise = random.uniform(-1.0, 1.0) * 0.4
        samples.append(AMPLITUDE * fade * (body * 0.8 + noise))
    return samples


def blips(notes: list[float], each: float) -> list[float]:
    samples: list[float] = []
    for frequency in notes:
        count = int(each * RATE)
        for i in range(count):
            fade = math.exp(-6.0 * i / count)
            samples.append(
                AMPLITUDE * fade * math.sin(2 * math.pi * frequency * i / RATE)
            )
    return samples


def pad(frequencies: list[float], seconds: float, tremolo_hz: float) -> list[float]:
    count = int(seconds * RATE)
    samples = []
    for i in range(count):
        t = i / RATE
        mix = sum(math.sin(2 * math.pi * f * t) for f in frequencies)
        mix /= len(frequencies)
        swell = 0.75 + 0.25 * math.sin(2 * math.pi * tremolo_hz * t)
        samples.append(AMPLITUDE * 0.6 * mix * swell)
    return samples


def main() -> None:
    write_wav("sfx_repair", thud(0.18))
    write_wav("sfx_pickup", blips([660.0, 880.0], 0.07))
    write_wav("sfx_dawn", sweep(220.0, 660.0, 1.2, 2.0))
    write_wav("sfx_night", sweep(330.0, 110.0, 1.2, 2.0))
    # Integer frequencies and integer LFO cycles over the loop length keep the seam clean.
    write_wav("music_day", pad([110.0, 165.0, 220.0], 16.0, 1.0))
    write_wav("music_night", pad([98.0, 117.0, 147.0], 16.0, 1.0))
    print("audio written to", OUT_DIR)


if __name__ == "__main__":
    main()
