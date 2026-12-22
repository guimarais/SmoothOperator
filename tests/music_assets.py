"""Check normal-play PCM assets and their intended loop boundaries."""
from array import array
from math import sqrt
from pathlib import Path
import sys
import wave

AUDIO = Path(__file__).resolve().parents[1] / "desktop" / "audio"
EXPECTED_BEATS = {"coastal": (128, 104), "night_shift": (160, 112), "grid_dub": (128, 88)}

for name, (beats, bpm) in EXPECTED_BEATS.items():
    with wave.open(str(AUDIO / f"{name}.wav"), "rb") as track:
        assert (track.getnchannels(), track.getframerate(), track.getsampwidth()) == (1, 22050, 2), name
        frames = track.getnframes()
        assert abs(frames - round(beats * 60 / bpm * track.getframerate())) <= 1, name
        samples = array("h", track.readframes(frames))
    if sys.byteorder != "little":
        samples.byteswap()
    rms = sqrt(sum(sample * sample for sample in samples) / len(samples)) / 32768
    assert 0.04 < rms < 0.09, (name, rms)
    assert max(abs(sample) for sample in samples) < 32767, name
    # Compare the samples that become adjacent when the PCM file is repeated.
    assert abs(samples[0] - samples[-1]) < 164, (name, samples[0], samples[-1])
    print(f"{name}: {frames / 22050:.2f}s, RMS {rms:.4f}, join {abs(samples[0] - samples[-1]) / 32768:.5f}")
