"""Erzeugt die Motorbänke, Aufladung und Schubgeräusche aus Druckimpulsen. Benötigt NumPy."""
import json
from pathlib import Path
import wave

import numpy as np

OUT = Path(__file__).resolve().parents[2] / "godot/audio"
PROFILES = json.loads((OUT / "engines.json").read_text())
RATE = 32000
CYCLES = 24
TAU = np.pi * 2
FRAMES = round(CYCLES * RATE * 120 / PROFILES["reference_rpm"])


def write(name, signal):
    with wave.open(str(OUT / (name + ".wav")), "wb") as stream:
        stream.setparams((1 if signal.ndim == 1 else signal.shape[1], 2, RATE, 0, "NONE", "not compressed"))
        stream.writeframes(np.rint(np.clip(signal, -1, 1) * 32767).astype("<i2").tobytes())


def band_noise(rng, size, rate, low, high):
    # Periodische Filterung: Der letzte Abtastwert hat denselben Nachbarn wie im Loop.
    f = np.fft.rfftfreq(size, 1 / rate)
    shape = (1 - np.exp(-(f / low)**2)) * np.exp(-(f / high)**4)
    signal = np.fft.irfft(np.fft.rfft(rng.normal(size=size)) * shape, n=size)
    return signal / np.sqrt(np.mean(signal**2))


def swap_profile(key):
    firing = PROFILES["firing"][key]
    n = len(firing["order"])
    scale = np.clip((5 / n)**0.24, 0.77, 1.24)
    return dict(**firing, runner_ms=[1.05 + 0.32 * np.cos(i * 2.4) for i in range(n)],
                exhaust_modes_hz=np.array([123, 241, 487, 930, 1740]) * scale,
                intake_modes_hz=np.array([362, 765, 1460, 2660]) * scale,
                rpm=PROFILES["swap_rpm"], seed=7100 + n)


def schedule(profile):
    """Impulswinkel, Zylinderindex, Sammler und Abstand zum Vorgänger im selben Sammler."""
    order = np.array(profile["order"]) - 1
    n = len(order)
    intervals = np.resize(profile.get("interval", [720 / n]), n)
    assert sorted(order) == list(range(n)) and np.isclose(sum(intervals), 720)
    angles = np.cumsum(intervals) - intervals
    banks = profile.get("bank", "L" * n)
    assert len(banks) == n
    collectors = np.array([int(banks[i] == "R") for i in order])
    gaps = np.empty(n)
    for bank in set(collectors):
        phase = angles[collectors == bank]
        gaps[collectors == bank] = (phase - np.roll(phase, 1)) % 720
    return list(zip(angles, order, collectors, gaps))


def exhaust_pulses(profile, rpm, rate, rng):
    events = schedule(profile)
    n = len(events)
    impulses = np.zeros((2 if "bank" in profile else 1, FRAMES))
    valves = np.zeros(FRAMES)
    # Nicht an den 240-Hz-Physiktakt binden. Jede Zündung hat einen Winkel
    # im 720°-Zyklus. Die Laufzeit im jeweiligen Krümmer folgt erst danach.
    variance = 1000 / rpm
    for cycle in range(CYCLES):
        for angle, cylinder, bank, gap in events:
            runner = profile["runner_ms"][cylinder]
            jitter = rng.normal() * (0.008 + 0.045 * variance) / n
            t = (cycle + angle / 720 + jitter) * FRAMES / CYCLES
            amplitude = (.90 + .19 * np.cos(cylinder * 2.2)) * (1 + variance * rng.uniform(-.2,.2))
            # Der Sammler ist nach kurzem Abstand noch unter Druck.
            residual = np.exp(-gap / (6 * rpm * .006))
            arrival = round(t + runner * .001 * rate)
            impulses[bank, arrival % FRAMES] += amplitude * (1 - .34 * residual)
            valves[round(t + FRAMES / CYCLES * .48) % FRAMES] += 1 + .08 * np.sin(cylinder)
    return np.fft.rfft(impulses), np.fft.rfft(valves)


def pipe_response(f, modes, strengths):
    # Gedämpfte Resonanzen samt Direktanteil, mit Phase für die Auslöschungen im Sammler.
    response = np.full(f.shape, 0.36, dtype=complex)
    for hz, strength in zip(modes, strengths):
        ratio = f / hz
        response += strength * 0.67j * ratio / (1 - ratio**2 + 0.67j * ratio)
    return response


def stem(source, f, rate, modes, strengths, width, noise, breath):
    # Schneller Druckanstieg, langsamer Abfall und anschließende Verdünnungswelle.
    iw = 1j * TAU * f
    pulse = (1 / (1 + iw * width) - 1 / (1 + iw * width * 3.8)) / (1 + iw * 0.00015)
    excitation = np.fft.irfft(source * pulse) * rate * width
    turbulent = excitation * (1 + breath * noise)
    shaped = np.fft.rfft(turbulent) * pipe_response(f, modes, strengths)
    shaped *= (1 - np.exp(-(f / 31)**2)) * np.exp(-(f / min(8500, rate * 0.43))**6)
    return np.fft.irfft(shaped)


def bake_car(name, profile):
    bank = []
    for rpm in profile["rpm"]:
        # Einheitliches Kurbelwinkelraster. Die virtuelle Abtastrate erhält die Rohrresonanzen in Hz.
        rate = RATE * rpm / PROFILES["reference_rpm"]
        f = np.fft.rfftfreq(FRAMES, 1 / rate)
        rng = np.random.default_rng(profile["seed"])
        fire, valve = exhaust_pulses(profile, rpm, rate, rng)
        noise = band_noise(rng, FRAMES, rate, 380, 5400)
        exhaust = profile["exhaust_modes_hz"]
        # Zwei getrennte Sammler mit eigenen Resonanzen und Weglängen.
        # Der Übersprechanteil erhält auch im Monomix den Rhythmus der Bänke.
        def exhaust_pair(gains, width, breath):
            left = stem(fire[0], f, rate, exhaust, gains, width, noise, breath)
            if len(fire) == 1:
                return left
            delay = np.exp(-1j * TAU * f * .00058)
            right = stem(fire[1] * delay, f, rate, np.asarray(exhaust)*.945, gains,
                         width, np.roll(noise, 243), breath)
            # Unterschiedliche Dämpfung am ersten Auslass unterhalb von 230 Hz.
            # Die tiefen Teilordnungen entstehen aus den echten Impulsabständen.
            body = np.fft.irfft(np.fft.rfft(left) / (1 + (f / 230)**4))
            return np.stack((left + .29*right + .59*body, .57*left + .79*right + .53*body))
        coast = exhaust_pair([1.9, 1.1, .8, .4, .2], .00165, .21)
        power = exhaust_pair([1.55, 1.7, 1.3, 1., .7], .00062, .35)
        intake = stem(valve, f, rate, profile["intake_modes_hz"], [1.1, 1.6, 1.3, 0.85],
                      0.00053, noise, 0.65)
        # Die Ansaugung enthält auch Strömungsgeräusch zwischen den Ventilöffnungen.
        intake += 0.032 * noise
        if len(fire) == 2:
            intake = np.stack((intake, intake))
        for signal, drive in [(coast, 1.12), (power, 1.26), (intake, 1.0)]:
            colored = np.tanh(signal * drive / np.quantile(np.abs(signal), 0.985))
            # Gleichanteil der Sättigung entfernen. Den Abgastrakt bei den
            # hohen Ordnungen dämpfen und den Körperklang im Bass erhalten.
            transfer = (1 - np.exp(-(f / 28)**2)) / np.sqrt(1 + (f / 1100)**1.85)
            colored = np.fft.irfft(np.fft.rfft(colored) * transfer)
            level = max(np.sqrt(np.mean(colored**2)) / .305, np.max(np.abs(colored)) / .83)
            bank.append((colored / level).T)
    write(name, np.concatenate(bank))


def bake_turbo():
    rng = np.random.default_rng(907)
    t = np.arange(RATE * 2) / RATE
    hiss = band_noise(rng, len(t), RATE, 1450, 7000)
    # Langsam wandernde Schaufeltöne und breitbandiges Verdichterrauschen.
    phase = TAU * 2140 * t + 2.5 * np.sin(TAU * 3 * t) + 1.1 * np.sin(TAU * 8.5 * t)
    whistle = np.sin(phase) + 0.2 * np.sin(phase * 2)
    write("compressor", 0.125 * whistle + 0.075 * hiss)
    t = np.arange(round(RATE * 0.43)) / RATE
    flow = band_noise(rng, len(t), RATE, 720, 5900)
    envelope = (1 - np.exp(-t / 0.009)) * np.exp(-t / 0.092)
    flutter = 0.74 + 0.26 * np.cos(TAU * (33 * t - 20 * t**2))
    write("relief", 0.67 * np.tanh(flow) * envelope * flutter * np.minimum(1, (t[-1] - t) / 0.025))


def bake_induction():
    # Je eine Sekunde pro Schleife. Mechanische Stimmen beziehen sich auf
    # 3000/min, elektrische auf die normierte Verdichterdrehzahl.
    rng = np.random.default_rng(745)
    t = np.arange(RATE) / RATE
    sounds = []
    # Grundton, Obertonstärken, Stärke und Frequenzbereich des Strömungsgeräuschs.
    for hz, harmonics, breath, low, high in [
            (450, [.75, 1., .48, .17, .08], .30, 390, 3500),   # Roots
            (650, [1., .58, .26, .12], .24, 680, 4700),        # Schraube
            (1580, [.7, .32, .12], .56, 1000, 5800),          # Radial
            (2640, [.82, .21, .10], .34, 900, 5900),          # elektrisch
            (1150, [.76, .64, .29], .47, 430, 4800),          # Druckwellen
            (300, [.74, .94, .64, .21, .14], .38, 410, 3400)]:  # Spirale
        phase = TAU * hz * t + .17 * np.sin(TAU * 7 * t) + .09 * np.cos(TAU * 13 * t)
        tone = sum(g * np.sin(k * phase + .6 * k) for k, g in enumerate(harmonics, 1))
        flow = band_noise(rng, RATE, RATE, low, high)
        tone = tone * (.88 + .12 * np.cos(TAU * 50 * t)) + breath * flow
        sounds.append(.52 * np.tanh(.57 * tone))
    write("induction", np.concatenate(sounds))

    # Kurzer Auspuffstoß mit tiefer werdender Rohrresonanz und schnellem Anriss.
    t = np.arange(round(.16 * RATE)) / RATE
    pulse = np.sin(TAU * (96 * t + 2.7 * (1 - np.exp(-48 * t))))
    pulse += .65 * band_noise(rng, len(t), RATE, 105, 1900) * np.exp(-t * 54)
    pulse += .55 * band_noise(rng, len(t), RATE, 810, 6500) * np.exp(-t * 160)
    write("overrun", np.tanh(pulse * 1.8) * (1 - np.exp(-t * 2600)) * np.exp(-t * 33))


if __name__ == "__main__":
    for key in ("groupB", "compact", "wrc", "wrc27"):
        bake_car(key, PROFILES[key])
    for key in PROFILES["firing"]:
        if key not in ("4", "5"):
            bake_car("swap_" + key, swap_profile(key))
    bake_turbo()
    bake_induction()
