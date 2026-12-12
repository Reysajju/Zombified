#!/usr/bin/env python3
"""Paposh Zombie - procedural audio generator (SFX + music, WAV 22050Hz mono).

All audio is synthesized here: no third-party samples. Rain bed is mixed
into the music loops to match the rainy Karachi night mood.
"""
import os
import wave
import numpy as np

SR = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "audio")
SFX_DIR = os.path.join(OUT, 'sfx')
MUS_DIR = os.path.join(OUT, 'music')

def write_wav(path, data, gain=0.9):
    data = np.clip(data * gain, -1, 1)
    pcm = (data * 32767).astype(np.int16)
    with wave.open(path, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    print('wrote', path, f'{os.path.getsize(path)//1024}KB', f'{len(data)/SR:.1f}s')

def t(dur):
    return np.linspace(0, dur, int(SR * dur), endpoint=False)

def env_adsr(n, a=0.01, r=0.3):
    e = np.ones(n)
    an = max(1, int(a * SR))
    rn = max(1, int(r * SR))
    e[:an] = np.linspace(0, 1, an)
    if rn < n:
        e[-rn:] *= np.linspace(1, 0, rn)
    return e

def noise(n):
    return np.random.default_rng(7).uniform(-1, 1, n)

# ------------------------------------------------------------------ SFX
def sfx_shoot():
    n = t(0.16)
    # punchy noise burst + low thump
    body = noise(len(n)) * np.exp(-n * 34)
    thump = np.sin(2 * np.pi * 110 * (1 - n * 2)) * np.exp(-n * 26) * 0.7
    click = np.sin(2 * np.pi * 1400 * n) * np.exp(-n * 90) * 0.5
    write_wav(f'{SFX_DIR}/shoot.wav', body * 0.8 + thump + click, 0.55)

def sfx_reload():
    n1 = t(0.05); n2 = t(0.05)
    click1 = np.sin(2 * np.pi * 900 * n1) * np.exp(-n1 * 120)
    gap = np.zeros(int(SR * 0.09))
    click2 = np.sin(2 * np.pi * 650 * n2) * np.exp(-n2 * 100)
    clack = noise(int(SR * 0.03)) * 0.4
    write_wav(f'{SFX_DIR}/reload.wav', np.concatenate([click1, gap, click2, clack]), 0.5)

def sfx_jump():
    n = t(0.18)
    blip = np.sin(2 * np.pi * (300 + 900 * n / 0.18) * n) * env_adsr(len(n), 0.02, 0.12)
    write_wav(f'{SFX_DIR}/jump.wav', blip, 0.4)

def sfx_hurt():
    n = t(0.22)
    buzz = np.sign(np.sin(2 * np.pi * 160 * n)) * env_adsr(len(n), 0.01, 0.18)
    write_wav(f'{SFX_DIR}/hurt.wav', buzz, 0.45)

def sfx_zdeath():
    n = t(0.5)
    freq = 220 * (1 - n * 0.8)
    growl = np.sign(np.sin(2 * np.pi * freq * n)) * env_adsr(len(n), 0.02, 0.45)
    squelch = noise(len(n)) * np.exp(-n * 9) * 0.25
    write_wav(f'{SFX_DIR}/zdeath.wav', growl + squelch, 0.5)

def sfx_coin():
    n = t(0.14)
    ding = np.sin(2 * np.pi * 1750 * n) * env_adsr(len(n), 0.005, 0.12) * 0.7
    ding += np.sin(2 * np.pi * 2637 * n) * env_adsr(len(n), 0.005, 0.1) * 0.3
    write_wav(f'{SFX_DIR}/coin.wav', ding, 0.35)

def sfx_ammo():
    n = t(0.12)
    clack = noise(len(n)) * np.exp(-n * 60)
    tone = np.sin(2 * np.pi * 480 * n) * np.exp(-n * 40) * 0.4
    write_wav(f'{SFX_DIR}/ammo.wav', clack + tone, 0.45)

def sfx_medkit():
    n = t(0.35)
    arp = np.zeros(len(n))
    for i, f in enumerate([520, 660, 880]):
        ni = t(0.35)
        arp += np.sin(2 * np.pi * f * ni) * env_adsr(len(ni), 0.02, 0.3) * 0.33
    write_wav(f'{SFX_DIR}/medkit.wav', arp, 0.4)

def sfx_boss_roar():
    n = t(0.9)
    freq = 70 + 40 * np.sin(2 * np.pi * 1.4 * n)
    growl = np.sign(np.sin(2 * np.pi * freq * n)) * env_adsr(len(n), 0.06, 0.7)
    sub = np.sin(2 * np.pi * 55 * n) * env_adsr(len(n), 0.06, 0.7) * 0.6
    write_wav(f'{SFX_DIR}/boss_roar.wav', growl + sub, 0.55)

def sfx_boss_slam():
    n = t(0.6)
    boom = np.sin(2 * np.pi * (90 * np.exp(-n * 5)) * n) * np.exp(-n * 7)
    rumble = noise(len(n)) * np.exp(-n * 6) * 0.35
    write_wav(f'{SFX_DIR}/boss_slam.wav', boom + rumble, 0.6)

def sfx_checkpoint():
    n = t(0.4)
    arp = np.zeros(len(n))
    for i, f in enumerate([440, 550, 660]):
        ni = t(0.4)
        arp += np.sin(2 * np.pi * f * ni) * env_adsr(len(ni), 0.03, 0.35) * 0.3
    write_wav(f'{SFX_DIR}/checkpoint.wav', arp, 0.4)

def sfx_win():
    n = t(1.4)
    out = np.zeros(len(n))
    for i, f in enumerate([392, 494, 587, 784]):
        ni = t(0.28)
        note = np.sin(2 * np.pi * f * ni) * env_adsr(len(ni), 0.02, 0.2)
        start = i * int(0.28 * SR)
        end = min(start + len(ni), len(out))
        out[start:end] += note[:end - start]
    write_wav(f'{SFX_DIR}/win.wav', out, 0.45)

def sfx_lose():
    n = t(0.9)
    out = np.zeros(len(n))
    for i, f in enumerate([330, 262, 196]):
        ni = t(0.3)
        note = np.sin(2 * np.pi * f * ni) * env_adsr(len(ni), 0.02, 0.25)
        out[i * int(0.3 * SR):i * int(0.3 * SR) + len(ni)] += note
    write_wav(f'{SFX_DIR}/lose.wav', out, 0.45)

def sfx_uiclick():
    n = t(0.05)
    tick = np.sin(2 * np.pi * 1100 * n) * np.exp(-n * 100)
    write_wav(f'{SFX_DIR}/uiclick.wav', tick, 0.3)

def sfx_empty():
    n = t(0.09)
    click = np.sin(2 * np.pi * 2000 * n) * np.exp(-n * 80)
    write_wav(f'{SFX_DIR}/empty.wav', click, 0.35)

# ------------------------------------------------------------------ music
def rain_bed(dur, level=0.05, seed=4):
    rng = np.random.default_rng(seed)
    n = int(SR * dur)
    hiss = rng.uniform(-1, 1, n)
    # low-pass-ish smoothing for rain texture
    kernel = np.ones(24) / 24
    rain = np.convolve(hiss, kernel, mode='same')
    # occasional droplet ticks
    for _ in range(int(dur * 6)):
        p = rng.integers(0, n - 2000)
        d = rng.uniform(600, 1600)
        rain[p:p + 100] += np.sin(2 * np.pi * d * np.linspace(0, 100 / SR, 100)) * 0.2
    return rain * level

def synth_note(freq, dur, wave_kind='square', vol=0.2, detune=0.0):
    n = t(dur)
    if wave_kind == 'square':
        sig = np.sign(np.sin(2 * np.pi * (freq + detune) * n))
    elif wave_kind == 'saw':
        sig = 2 * ((freq * n) % 1) - 1
    else:
        sig = np.sin(2 * np.pi * freq * n)
    return sig * env_adsr(len(n), min(0.02, dur / 4), dur / 3) * vol

def kick(dur=0.22):
    n = t(dur)
    f = 120 * np.exp(-n * 8) + 40
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-n * 9) * 0.5

def music_level1():
    """Dark minor groove, 96bpm, A minor, 8 bars, loop-friendly, with rain + thunder."""
    bpm = 96
    beat = 60 / bpm
    bar = 4 * beat
    bars = 8
    total = bars * bar
    out = np.zeros(int(SR * total))
    # bass line (root notes, A minor progression Am F C G)
    prog = [110.0, 87.31, 130.81, 98.0]
    for b in range(bars):
        root = prog[b % 4]
        for i in range(4):  # eighth-note pulses
            start = int((b * bar + i * beat / 2) * SR)
            note = synth_note(root / 2, beat / 2 - 0.02, 'square', 0.16)
            end = min(start + len(note), len(out))
            out[start:end] += note[:end - start]
    # arp lead (A minor pentatonic sparse)
    arp_notes = [220.0, 261.63, 329.63, 392.0, 440.0]
    rng = np.random.default_rng(11)
    for b in range(bars):
        for i in range(8):
            if rng.random() < 0.45:
                f = arp_notes[rng.integers(0, len(arp_notes))]
                start = int((b * bar + i * beat / 2) * SR)
                note = synth_note(f, beat / 2.4, 'triangle', 0.07)
                end = min(start + len(note), len(out))
                out[start:end] += note[:end - start]
    # pad (detuned saws, low volume, chord roots)
    for b in range(bars):
        root = prog[b % 4]
        pad = synth_note(root, bar, 'saw', 0.05, 2.0) + synth_note(root * 1.5, bar, 'saw', 0.035, -2.0)
        start = int(b * bar * SR)
        end = min(start + len(pad), len(out))
        out[start:end] += pad[:end - start]
    # heartbeat kick each beat
    for b in range(bars):
        for i in range(4):
            start = int((b * bar + i * beat) * SR)
            k = kick()
            end = min(start + len(k), len(out))
            out[start:end] += k[:end - start]
    # thunder rumble twice per loop
    for b in (2, 6):
        start = int(b * bar * SR)
        n = t(1.2)
        thunder = noise(len(n)) * np.exp(-n * 2.2) * 0.22
        thunder = np.convolve(thunder, np.ones(40) / 40, mode='same')
        end = min(start + len(thunder), len(out))
        out[start:end] += thunder[:end - start]
    # rain bed
    out += rain_bed(total, 0.055)
    # normalize peak
    out = out / max(1.0, np.abs(out).max() * 1.15)
    write_wav(f'{MUS_DIR}/level1.wav', out, 0.75)

def music_menu():
    """Slow brooding ambient menu loop, 32s, rain heavy."""
    bpm = 60
    bar = 4 * 60 / bpm
    bars = 8
    total = bars * bar
    out = np.zeros(int(SR * total))
    prog = [110.0, 98.0, 87.31, 110.0]
    for b in range(bars):
        root = prog[b % 4]
        pad = synth_note(root / 2, bar * 1.05, 'saw', 0.06, 1.5) + synth_note(root, bar * 1.05, 'saw', 0.04, -1.5)
        start = int(b * bar * SR)
        end = min(start + len(pad), len(out))
        out[start:end] += pad[:end - start]
    # sparse bell notes
    rng = np.random.default_rng(3)
    for b in range(bars):
        for i in range(4):
            if rng.random() < 0.3:
                f = [220.0, 261.63, 329.63, 392.0][rng.integers(0, 4)]
                start = int((b * bar + i * 1.0) * SR)
                note = synth_note(f, 1.4, 'sine', 0.08)
                end = min(start + len(note), len(out))
                out[start:end] += note[:end - start]
    out += rain_bed(total, 0.07, seed=9)
    out = out / max(1.0, np.abs(out).max() * 1.2)
    write_wav(f'{MUS_DIR}/menu.wav', out, 0.7)

def main():
    os.makedirs(SFX_DIR, exist_ok=True)
    os.makedirs(MUS_DIR, exist_ok=True)
    sfx_shoot(); sfx_reload(); sfx_jump(); sfx_hurt(); sfx_zdeath()
    sfx_coin(); sfx_ammo(); sfx_medkit(); sfx_boss_roar(); sfx_boss_slam()
    sfx_checkpoint(); sfx_win(); sfx_lose(); sfx_uiclick(); sfx_empty()
    music_level1(); music_menu()
    print('ALL AUDIO DONE')

if __name__ == '__main__':
    main()
