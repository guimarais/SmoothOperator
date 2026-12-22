#!/usr/bin/env python3
"""Render the original, cyclic normal-play compositions (NumPy authoring tool).

The game only needs the resulting PCM WAV files, not Python or NumPy. Every
instrument and delay wraps around the period, so the loop joins naturally.
"""
from pathlib import Path
import wave
import numpy as np

RATE = 22050
OUT = Path(__file__).resolve().parents[1] / "desktop" / "audio"
RNG = np.random.default_rng(20261222)


def frequency(note):
    return 440.0 * 2.0 ** ((note - 69) / 12.0)


def envelope(t, length, attack, release):
    return np.minimum(1.0, t / attack) * np.minimum(1.0, np.maximum(0.0, (length - t) / release))


def pluck(note, length, kind):
    t = np.arange(round(length * RATE), dtype=np.float64) / RATE
    f = frequency(note)
    env = envelope(t, length, 0.006, min(0.10, length / 3))
    if kind == "guitar":
        # Plucked, slightly detuned pickup-like partials; not a sampled guitar.
        phase = 2 * np.pi * f * t + 0.035 * np.sin(2 * np.pi * 5.2 * t)
        tone = np.zeros_like(t)
        for harmonic, level in [(1, 1.0), (2, 0.55), (3, 0.24), (4, 0.13), (5, 0.08)]:
            tone += level * np.sin(harmonic * phase) * np.exp(-t * (1.25 + 0.95 * harmonic))
        tone += 0.13 * np.sin(2 * np.pi * f * 1.003 * t) * np.exp(-t * 1.5)
        return tone * env * 0.5
    if kind == "piano":
        mod = 1.8 * np.exp(-t * 4.0) * np.sin(2 * np.pi * f * 2.0 * t)
        return (np.sin(2 * np.pi * f * t + mod) + 0.24 * np.sin(2 * np.pi * f * 2.0 * t)) * np.exp(-t * 1.7) * env * 0.65
    if kind == "bass":
        phase = 2 * np.pi * f * t
        tone = np.sin(phase) + 0.27 * np.sin(phase * 2) * np.exp(-t * 3) + 0.12 * np.sin(phase * 3) * np.exp(-t * 5)
        return tone * np.exp(-t * 1.3) * env * 0.7
    if kind == "bell":
        phase = 2 * np.pi * f * t
        return (np.sin(phase) + 0.25 * np.sin(2.01 * phase)) * np.exp(-t * 2.8) * env * 0.7
    raise ValueError(kind)


def pad(note, length):
    t = np.arange(round(length * RATE), dtype=np.float64) / RATE
    f = frequency(note)
    tone = np.sin(2 * np.pi * f * t) + 0.25 * np.sin(2 * np.pi * 2 * f * t) + 0.18 * np.sin(2 * np.pi * 1.003 * f * t)
    return tone * envelope(t, length, 0.16, 0.30) * 0.6


def drum(kind):
    if kind == "kick":
        t = np.arange(round(0.36 * RATE), dtype=np.float64) / RATE
        phase = 2 * np.pi * (47 * t + 48 * 0.035 * (1 - np.exp(-t / 0.035)))
        return (np.sin(phase) * np.exp(-t * 14) + 0.12 * RNG.standard_normal(len(t)) * np.exp(-t * 85)) * np.minimum(1, t / 0.002)
    if kind == "snare":
        t = np.arange(round(0.28 * RATE), dtype=np.float64) / RATE
        noise = RNG.standard_normal(len(t))
        noise = (noise - np.r_[0, noise[:-1]]) * 0.5
        return (0.65 * noise * np.exp(-t * 17) + 0.35 * np.sin(2 * np.pi * 185 * t) * np.exp(-t * 23)) * np.minimum(1, t / 0.002)
    if kind == "hat":
        t = np.arange(round(0.09 * RATE), dtype=np.float64) / RATE
        noise = RNG.standard_normal(len(t))
        return (noise - np.r_[0, noise[:-1]]) * np.exp(-t * 48) * np.minimum(1, t / 0.002) * 0.5
    raise ValueError(kind)


def add(bus, audio, second, gain):
    """Place an event on a circular timeline, including any tail at the join."""
    start = round(second * RATE) % len(bus)
    pos = 0
    while pos < len(audio):
        amount = min(len(audio) - pos, len(bus) - start)
        bus[start:start + amount] += gain * audio[pos:pos + amount]
        pos += amount
        start = 0


def add_echo(bus, audio, second, gain, spacing, repeats=3):
    for i in range(repeats + 1):
        add(bus, audio, second + i * spacing, gain * 0.38 ** i)


def save(name, mix):
    # Match the existing playlist's headroom; deterministic PCM, no hard clipping.
    mix = mix / max(np.max(np.abs(mix)), 1e-12) * 0.374
    rms = np.sqrt(np.mean(mix * mix))
    if rms > 0.065:
        mix *= 0.065 / rms
    pcm = np.round(np.clip(mix, -1, 1) * 32767).astype("<i2")
    path = OUT / (name + ".wav")
    with wave.open(str(path), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(pcm.tobytes())
    print(f"{name}: {len(mix)/RATE:.2f}s, peak {np.max(np.abs(mix)):.3f}, rms {np.sqrt(np.mean(mix * mix)):.3f}")


def coastal():
    beat = 60.0 / 104.0
    bars = 32
    mix = np.zeros(round(bars * 4 * beat * RATE), dtype=np.float64)
    chords = [[50,54,57,61,64], [49,53,56,59,62], [54,57,61,64,68], [47,51,57,61,68],
              [52,55,59,62,66], [45,49,55,59,66], [54,57,61,64,68], [45,49,55,59,66]]
    roots = [38,37,42,35,40,33,42,33]
    phrases = [[66,69,71,73,71,69], [68,71,73,74,73,71], [69,73,76,73,71,69], [71,75,78,76,75,73],
               [71,74,76,78,76,74], [69,73,76,78,76,73], [66,69,73,76,73,69], [71,69,66,64,61,64]]
    kicks = [drum("kick") for _ in range(4)]
    snares = [drum("snare") for _ in range(4)]
    hats = [drum("hat") for _ in range(8)]
    for bar in range(bars):
        start = bar * 4 * beat
        section = bar // 8
        # First and last bars keep the energy light while remaining rhythmic.
        for when in [0.0, 1.5, 2.0, 2.75]:
            add(mix, kicks[(bar + round(when * 2)) % 4], start + when * beat, 0.25 if bar not in [0, 31] else 0.18)
        for when in [1.0, 3.0]:
            add(mix, snares[(bar + round(when)) % 4], start + when * beat, 0.14)
        for eighth in range(8):
            add(mix, hats[(bar + eighth) % 8], start + eighth * 0.5 * beat, 0.028 if eighth % 2 == 0 else 0.043)
        root = roots[bar % 8]
        for when, note, length in [(0,root,0.65), (0.75,root+7,0.27), (1.5,root+12,0.3), (2.0,root+7,0.42), (2.75,root+10 if bar % 8 in [1,3,7] else root+9,0.25), (3.25,root+7,0.28)]:
            add(mix, pluck(note, length, "bass"), start + when * beat, 0.15)
        chord = chords[bar % 8]
        for when in [0.0, 1.5, 2.5]:
            for i, note in enumerate(chord):
                add(mix, pluck(note + (12 if section == 2 and i > 2 else 0), 0.75, "piano"), start + when * beat + i * 0.007, 0.042)
        # Four phrases return with a contrasting, higher-register middle.
        if bar >= 2:
            notes = phrases[bar % 8]
            times = [0.25, 0.75, 1.25, 2.0, 2.5, 3.25]
            for i, (when, note) in enumerate(zip(times, notes)):
                if section == 1 and i in [1,4]:
                    note += 12
                if section == 2 and i % 2 == 1:
                    continue
                if bar == 31 and i >= 4:
                    continue
                sound = pluck(note, 0.48 if i < 5 else 0.65, "guitar")
                add_echo(mix, sound, start + when * beat, 0.12, beat * 0.75, 2)
    save("coastal", mix)


def night_shift():
    beat = 60.0 / 112.0
    bars = 40
    mix = np.zeros(round(bars * 4 * beat * RATE), dtype=np.float64)
    chords = [[48,51,55,58,62], [44,48,51,55,58], [51,55,58,62,65], [46,50,53,57,60],
              [48,51,55,58,62], [44,48,51,55,58], [41,44,48,51,55], [43,48,50,53,58]]
    roots = [36,32,39,34,36,32,41,31]
    motifs = [[75,74,70,67], [72,70,67,63], [74,70,67,65], [70,69,65,62]]
    kicks = [drum("kick") for _ in range(4)]
    hats = [drum("hat") for _ in range(8)]
    for bar in range(bars):
        start = bar * 4 * beat
        chord = chords[bar % 8]
        section = bar // 8
        for i, note in enumerate(chord[1:]):
            add(mix, pad(note, 4.2 * beat), start + i * 0.018, 0.025 if section in [0,4] else 0.032)
        for when in [0, 1, 2, 3]:
            add(mix, kicks[(bar + when) % 4], start + when * beat, 0.17 if bar % 8 != 7 or when != 3 else 0.11)
        for eighth in [1,3,5,7]:
            add(mix, hats[(bar + eighth) % 8], start + eighth * 0.5 * beat, 0.018 if section == 0 else 0.027)
        root = roots[bar % 8]
        for when, note, length in [(0,root,0.72), (1.5,root+7,0.38), (2.5,root,0.54), (3.25,root+12,0.30)]:
            add(mix, pluck(note, length, "bass"), start + when * beat, 0.12)
        # Dark chord stabs and tempo-synchronous dub delays wrap with the loop.
        for when in ([0.75, 2.75] if section != 2 else [1.25, 3.25]):
            for i, note in enumerate(chord[1:4]):
                sound = pluck(note, 0.50, "piano")
                add_echo(mix, sound, start + when * beat + i * 0.011, 0.026, beat * 0.75, 4)
        if bar >= 4 and bar % 2 == 0:
            motif = motifs[(bar // 2 + section) % len(motifs)]
            for i, note in enumerate(motif):
                if section == 2 and i == 2:
                    continue
                sound = pluck(note, 0.65, "bell")
                add_echo(mix, sound, start + [0.5, 1.5, 2.75, 3.5][i] * beat, 0.07, beat * 0.75, 4)
    save("night_shift", mix)


def grid_dub():
    global RNG
    RNG = np.random.default_rng(20261222)
    beat = 60.0 / 88.0
    bars = 32
    mix = np.zeros(round(bars * 4 * beat * RATE), dtype=np.float64)
    chords = [[45,48,52,55,59], [43,47,50,55,59], [41,45,48,52,57], [40,44,47,50,55],
              [45,48,52,55,59], [43,47,50,55,59], [38,41,45,48,53], [40,44,47,50,55]]
    roots = [33,31,29,28,33,31,26,28]
    motifs = [[72,69,64,67], [71,67,62,64], [69,65,60,64], [67,64,59,62]]
    kicks = [drum("kick") for _ in range(4)]
    hats = [drum("hat") for _ in range(8)]
    for bar in range(bars):
        start = bar * 4 * beat
        chord = chords[bar % 8]
        section = bar // 8
        for i, note in enumerate(chord[1:]):
            add(mix, pad(note, 4.2 * beat), start + i * 0.018, 0.025 if section in [0,4] else 0.032)
        for when in [0, 1.5, 2.5]:
            add(mix, kicks[int(bar + when) % 4], start + when * beat, 0.17 if bar % 8 != 7 or when != 3 else 0.11)
        for eighth in [1,3,5,7]:
            add(mix, hats[(bar + eighth) % 8], start + eighth * 0.5 * beat, 0.018 if section == 0 else 0.027)
        root = roots[bar % 8]
        for when, note, length in [(0,root,0.72), (1.5,root+7,0.38), (2.5,root,0.54), (3.25,root+12,0.30)]:
            add(mix, pluck(note, length, "bass"), start + when * beat, 0.12)
        # Dark chord stabs and tempo-synchronous dub delays wrap with the loop.
        for when in ([0.75, 2.75] if section != 2 else [1.25, 3.25]):
            for i, note in enumerate(chord[1:4]):
                sound = pluck(note, 0.50, "piano")
                add_echo(mix, sound, start + when * beat + i * 0.011, 0.026, beat * 0.75, 4)
        if bar >= 4 and bar % 2 == 0:
            motif = motifs[(bar // 2 + section) % len(motifs)]
            for i, note in enumerate(motif):
                if section == 2 and i == 2:
                    continue
                sound = pluck(note, 0.65, "bell")
                add_echo(mix, sound, start + [0.5, 1.5, 2.75, 3.5][i] * beat, 0.07, beat * 0.75, 4)
    save("grid_dub", mix)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    coastal()
    night_shift()
    grid_dub()
