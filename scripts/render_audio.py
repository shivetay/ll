"""LL-026, miks 1. Synteza offline, numpy 1.26.4 i soundfile 0.13.1."""
import csv
from pathlib import Path
import numpy as np
import soundfile as sf

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'game/assets/audio'
RATE = 48000
with (ROOT / 'docs/produkcja/audio.csv').open() as source:
    catalog = {row['id']: row for row in csv.DictReader(source)}


def samples(duration):
    return np.arange(round(RATE * duration)) / RATE


def write(name, data, peak):
    data = data * (peak / np.max(np.abs(data)))
    with sf.SoundFile(OUT / name, 'w', RATE, 1 if data.ndim == 1 else 2) as stream:
        for i in range(0, len(data), 8192):
            stream.write(data[i:i+8192])


def effect(key, variant):
    rng = np.random.default_rng(int(key[1:3]) * 10 + variant)
    t = samples(int(catalog[key[:3]]['ref_ms']) / 1000)
    y = np.zeros_like(t)
    pitch = [1, .92, 1.08][variant]
    noise = rng.normal(size=len(t))

    def strike(at, freq, decay, gain, grit=0):
        x = np.maximum(0, t - at)
        envelope = (1 - np.exp(-x * 1300)) * np.exp(-x / decay)
        phase = np.pi * 2 * freq * pitch * x
        y[:] += gain * envelope * (np.sin(phase) + .43 * np.sin(2.07 * phase)
                                   + .19 * np.sin(3.21 * phase) + grit * noise)

    def rub(at, length, width, gain):
        grain = np.convolve(noise, np.ones(width) / np.sqrt(width), 'same')
        y[:] += gain * grain * np.sin(np.pi * np.clip((t-at)/length, 0, 1))**2

    if key == 'S29_bark':
        for start in [0, .32]:
            x = np.clip(t - start, 0, .22)
            phase = 2*np.pi*(170*x + 16*np.sin(12*x))
            y += np.sin(np.pi*x/.22)**2 * np.tanh(2*np.sin(phase) + np.sin(4*phase) + .2*noise)
    elif key in ('S12', 'S06', 'S16', 'S17'):
        width = dict(S12=15, S06=3, S16=23, S17=61)[key]
        rub(0, t[-1]*.71, width+variant, .6)
        rub(t[-1]*.44, t[-1]*.56, width*2, .5)
        if key == 'S16':
            y += np.sin(2*np.pi*t*(141+62*t))*np.sin(np.pi*t/t[-1])**3
        if key == 'S17':
            for at in rng.uniform(.03, .79, 10):
                strike(at, rng.uniform(610, 2450), .008, .7, .4)
    elif key in ('S09', 'S10', 'S11'):
        strike(.01, [97, 157, 69][int(key[1:])-9], .038, 1, .14)
        rub(.03, .17, 7 if key == 'S09' else 41, .32)
        strike(.12, 72, .036, .58, .12)
        if key == 'S11':
            rub(.13, .22, 32, .42)
    elif key == 'S31':
        rub(0, 1.15, 530, .6)
        y += np.sin(2*np.pi*t*(61-7*t))*np.sin(np.pi*t/1.15)**2
    else:
        notes = {
            'S01': [372, 584], 'S04': [812, 228, 107], 'S07': [1620, 2200, 1820, 2410],
            'S15': [1250, 467, 751, 192], 'S20': [690, 331], 'S25': [294, 440, 587],
            'S29': [294, 311, 220], 'S29_alarm': [392, 587, 392],
            'S29_trap': [1770, 754, 239], 'S29_plan': [220, 330, 262],
        }[key]
        for i, freq in enumerate(notes):
            strike(t[-1]*.56*i/len(notes), freq, t[-1]*.13, 1, .12 if t[-1]<.5 else .012)
    y *= np.clip((t[-1]-t)*40, 0, 1)
    write(key + ['', '_b', '_c'][variant] + '.wav', y, .38)


def music(key, phrase):
    beat = 60/int(catalog[key]['bpm'])
    # Trzy warianty po 16 taktów, wybrzmienia przechodzą przez granicę pętli.
    n = round(beat*RATE*64*3)
    mix = np.zeros((n, 2))
    t = samples(beat*4)
    for bar in range(48):
        part = bar // 16
        bass = [38, 38, 36, 34, 38, 41, 33, 36][bar % 8]
        for i, offset in enumerate([-1] + phrase[bar % len(phrase)]):
            if offset == -2:
                continue
            drone = i == 0
            midi = bass if drone else bass + 12 + offset + (12 if part == 1 and i == 2 else 0)
            if part == 2 and i == 3:
                midi += 5
            f = 440 * 2**((midi-69)/12)
            phase = 2*np.pi*f*t + .055*np.sin(t*29)
            if drone:
                wave = .42*np.sin(np.pi*t/(4*beat))**2*(np.sin(phase)+.28*np.sin(phase*1.501))
            else:
                wave = sum(np.sin(phase*h)*np.exp(-t*(1.6+.45*h))/h for h in range(1, 8))
                wave *= (1-np.exp(-300*t))*np.clip((t[-1]-t)*8, 0, 1)
            pan = .5 if drone else [.29, .67, .46][i%3]
            start = round((bar*4 + max(0, i-1))*beat*RATE)
            for delay, gain in [(0, 1), (.113, .17), (.327, .12), (.519, .07)]:
                idx = (start + round(delay*RATE) + np.arange(len(t))) % n
                mix[idx] += wave[:, None]*gain*np.sqrt([pan, 1-pan])
                pan = 1-pan
    write(key+'.ogg', mix, .24)


for code in 'S01 S04 S06 S07 S09 S10 S11 S12 S15 S16 S17 S20 S25 S29 S29_alarm S29_bark S29_trap S29_plan S31'.split():
    for take in range(3 if code in ('S01', 'S09', 'S10', 'S11', 'S12') else 1):
        effect(code, take)
music('M07', [[7, -2, -2, 12], [-2], [3, -2, 7], [5]])
music('M08', [[0, 7, 12, 7], [0, 7, 3, 7], [0, 5, 7, 12], [0, 7, 5, 3]])
music('M10', [[0, 7, 10], [12, -2, 7, 5], [3, 7, -2, 12], [7, -2, 5]])
