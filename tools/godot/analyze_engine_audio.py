"""Vergleicht Aufnahmen anhand ihrer Bandenergie. Benötigt NumPy und SoundFile."""
import argparse
from pathlib import Path

import numpy as np
import soundfile as sf


def band_share(path):
    """Median der Energieanteile im lautesten Fünftel der 200-ms-Fenster."""
    with sf.SoundFile(path) as src:
        n = round(src.samplerate * .2)
        freq = np.fft.rfftfreq(n, 1 / src.samplerate)
        bands = np.searchsorted(freq, [50, 300, 1000, 4000, 9000])
        if freq[-1] < 9000:
            raise ValueError(f"{path}: Abtastrate zu gering")
        window = np.hanning(n)
        energy = []
        for block in src.blocks(blocksize=n, always_2d=True):
            if len(block) < n:
                break
            power = np.abs(np.fft.rfft(block.mean(axis=1) * window))**2
            energy.append([power[a:b].sum() for a, b in zip(bands, bands[1:])])
    if not energy or not np.any(energy):
        raise ValueError(f"{path}: keine auswertbaren Fenster")
    energy = np.array(energy)
    total = energy.sum(axis=1)
    loud = (total > 0) & (total >= np.quantile(total, .80))
    return np.median(energy[loud] / total[loud, None], axis=0) * 100


def firing_levels(path):
    """Nur für die konstante Phase der Umbauproben mit 3000/min."""
    with sf.SoundFile(path) as src:
        rate = src.samplerate
        src.seek(round(.48 * rate))
        data = src.read(round(.80 * rate), always_2d=True).mean(axis=1)
    window = np.hanning(len(data))
    spectrum = 2 * np.abs(np.fft.rfft(data * window)) / window.sum()
    bins = np.rint(np.array([75, 125, 200, 400]) * len(data) / rate).astype(int)
    return 20 * np.log10(np.maximum(1e-8, spectrum[bins]))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("files", nargs="+", type=Path)
    parser.add_argument("--swaps", action="store_true", help="Zusätzlich Pegel der Umbauproben messen")
    args = parser.parse_args()
    print("Bandanteile in % für 50–300, 300–1000, 1000–4000 und 4000–9000 Hz")
    if args.swaps:
        print("Daneben Pegel in dBFS bei 75, 125, 200 und 400 Hz")
    for path in args.files:
        print(path.name, band_share(path).round(2),
              firing_levels(path).round(1) if args.swaps else "")
