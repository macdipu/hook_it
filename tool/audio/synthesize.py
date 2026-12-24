"""Synthesises every sound and music loop of the game (ADR-0023).

    python3 tool/audio/synthesize.py [--only name,name]

Needs numpy, and ffmpeg for the music. Writes ``assets/audio/sfx/*.wav``
(44.1 kHz mono) and ``assets/audio/music/*.m4a``. Nothing is sampled, so
there is nothing to license, and the noise is seeded: the same script always
gives the same sounds. File names match ``Sfx`` in ``lib/core/feedback/``;
a world's music is named after its theme.
"""

import os
import subprocess
import sys
import tempfile
import wave

import numpy as np

SR = 44100
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SFX = os.path.join(ROOT, "assets", "audio", "sfx")
MUSIC = os.path.join(ROOT, "assets", "audio", "music")
TAU = 2 * np.pi


# ---- Building blocks -------------------------------------------------------

def t_of(seconds):
    return np.arange(int(seconds * SR)) / SR


def decay(t, tau, attack=0.002):
    return np.minimum(t / attack, 1) * np.exp(-t / tau)


def sine(freq, t):
    """A sine whose frequency may be an array (a glide)."""
    f = np.broadcast_to(np.asarray(freq, float), t.shape)
    return np.sin(TAU * np.cumsum(f) / SR)


def glide(a, b, t, tau):
    return b + (a - b) * np.exp(-t / tau)


def noise(t, seed):
    return np.random.default_rng(seed).uniform(-1, 1, len(t))


def band(x, lo, hi):
    """A soft-edged band-pass by FFT."""
    f = np.fft.rfftfreq(len(x), 1 / SR)
    gain = 1 / (1 + (lo / np.maximum(f, 1e-3)) ** 4) / (1 + (f / hi) ** 4)
    return np.fft.irfft(np.fft.rfft(x) * gain, len(x))


def modes(t, partials):
    """Struck-object partials: (frequency, level, decay seconds)."""
    return sum(a * np.sin(TAU * f * t) * np.exp(-t / d) for f, a, d in partials)


def place(parts):
    """Mixes (start seconds, samples) into one buffer."""
    n = max(int(s * SR) + len(x) for s, x in parts)
    out = np.zeros(n)
    for s, x in parts:
        i = int(s * SR)
        out[i:i + len(x)] += x
    return out


def bell(freq, seconds=0.6, bright=1.0):
    t = t_of(seconds)
    return modes(t, [(freq, 1, seconds * .35), (freq * 2.01, .45 * bright, seconds * .22),
                     (freq * 3.9, .22 * bright, seconds * .1), (freq * 6.1, .1 * bright, seconds * .05)])


# ---- Sound effects ---------------------------------------------------------

def impact(kind, v):
    """One of a few variations [v] of something hitting something."""
    k = 1 + (v - 1) * 0.07
    t = t_of(0.45)
    click = band(noise(t, 100 + v), 800, 6000) * np.exp(-t / .004)
    if kind == "wood":
        return modes(t, [(185 * k, 1, .05), (410 * k, .7, .035), (930 * k, .35, .018)]) + click * .5
    if kind == "metal":
        return modes(t, [(320 * k, .8, .09), (872 * k, .6, .13), (1490 * k, .4, .09), (2710 * k, .2, .05)]) + click * .5
    if kind == "stone":
        return modes(t, [(95 * k, 1, .05), (210 * k, .5, .03)]) + band(noise(t, 120 + v), 150, 1500) * np.exp(-t / .03) * .8
    if kind == "ice":
        return modes(t, [(1250 * k, .6, .05), (2380 * k, .5, .035), (3900 * k, .3, .02)]) + click * .6
    # Rubber: a short falling "boing".
    return sine(glide(330 * k, 150 * k, t, .04), t) * decay(t, .07) + click * .15


def make_sfx():
    s = {}
    t = t_of(.09)
    s["tap"] = sine(glide(760, 420, t, .012), t) * decay(t, .018) + band(noise(t, 1), 1500, 6000) * np.exp(-t / .003) * .25
    t = t_of(.05)
    s["aim_tick"] = modes(t, [(1900, 1, .007), (3100, .4, .004)])
    t = t_of(.32)
    s["fire"] = (band(noise(t, 2), 500, 4500) * np.exp(-((t - .05) / .055) ** 2) * .9
                 + sine(glide(240, 720, t, .07), t) * decay(t, .07) * .7
                 + sine(glide(170, 60, t, .02), t) * decay(t, .04) * .9)
    t = t_of(.4)
    s["attach"] = modes(t, [(640, .9, .08), (1130, .8, .11), (1905, .5, .07), (3010, .3, .04)]) + sine(150, t) * decay(t, .03)
    t = t_of(.55)
    twang = sum(np.sin(TAU * 196 * h * t * (1 + .01 * np.exp(-t / .05))) / h * np.exp(-t * h / .22) for h in range(1, 9))
    s["reanchor"] = twang * .7 + modes(t, [(1130, .5, .08), (1905, .4, .05)])
    t = t_of(.2)
    s["release"] = sine(glide(520, 190, t, .04), t) * decay(t, .05) + band(noise(t, 3), 1200, 7000) * np.exp(-t / .012) * .5
    t = t_of(.3)
    s["snap"] = band(noise(t, 4), 900, 9000) * np.exp(-t / .016) + sine(glide(900, 120, t, .025), t) * decay(t, .05) * .8
    t = t_of(.22)
    s["miss"] = modes(t, [(140, 1, .05), (235, .5, .03)]) + band(noise(t, 5), 200, 1200) * np.exp(-t / .02) * .4
    # Eight ratchet clicks that loop without a seam.
    click_t = t_of(.05)
    click = modes(click_t, [(1450, .7, .006), (2600, .4, .004), (420, .5, .01)])
    reel = np.zeros(int(.48 * SR))
    for i in range(8):
        at = int(i * .06 * SR)
        reel[at:at + len(click)] += click[:len(reel) - at] * (1 if i % 2 == 0 else .72)
    s["reel"] = reel
    for kind in ("rubber", "wood", "metal", "stone", "ice"):
        for v in (1, 2, 3):
            s[f"hit_{kind}_{v}"] = impact(kind, v)
    t = t_of(.16)
    s["pop"] = sine(glide(480, 1500, t, .02), t) * decay(t, .02) + band(noise(t, 6), 600, 9000) * np.exp(-t / .007)
    t = t_of(1.1)
    s["boom"] = (sine(glide(130, 34, t, .09), t) * decay(t, .28)
                 + band(noise(t, 7), 40, 900) * np.exp(-t / .16) + band(noise(t, 8), 900, 7000) * np.exp(-t / .03) * .6)
    t = t_of(.6)
    s["splash"] = band(noise(t, 9), 500, 5000) * decay(t, .11, .015) + sine(glide(260, 720, t, .09), t) * np.exp(-((t - .16) / .05) ** 2) * .35
    s["gear"] = place([(0, bell(1318, .5)), (.07, bell(1976, .6))])
    s["lever"] = place([(0, impact("metal", 1) * .8), (.09, impact("wood", 3)), (.1, impact("metal", 3) * .5)])
    s["button"] = place([(0, impact("stone", 3) * .6), (.03, bell(880, .22, .4) * .6)])
    t = t_of(.55)
    rumble = band(noise(t, 10), 90, 700) * (.6 + .4 * np.sign(np.sin(TAU * 21 * t)))
    s["gate"] = rumble * np.sin(np.pi * np.minimum(t / .55, 1)) ** .5 * .8 + modes(t, [(290, .3, .15)])
    t = t_of(.6)
    s["spring"] = sine(260 + 170 * np.exp(-t / .2) * np.sin(TAU * 17 * t) + 200 * np.exp(-t / .05), t) * decay(t, .17)
    crack = t_of(.05)
    s["crack"] = place([(d, band(noise(crack, 20 + i), 500, 6000) * np.exp(-crack / .006) * g)
                        for i, (d, g) in enumerate([(0, 1), (.035, .6), (.06, .9), (.11, .5)])] + [(0, impact("wood", 1) * .7)])
    t = t_of(.55)
    s["lost"] = sine(np.where(t < .2, glide(420, 330, t, .08), glide(300, 170, np.maximum(t - .2, 0), .1)), t) * np.where(t < .2, decay(t, .2), decay(np.maximum(t - .2, 0), .16))
    s["win"] = place([(i * .11, bell(f, .9, .7)) for i, f in enumerate([523, 659, 784, 1047])]
                     + [(.46, bell(f, 1.4, .5) * .6) for f in (1047, 1319, 1568)])
    for i, f in enumerate((784, 988, 1319), 1):
        s[f"star_{i}"] = place([(0, bell(f, .6)), (.05, bell(f * 1.5, .5) * .5)])
    s["coins"] = place([(i * .055, bell(f, .28, 1.4) * .8) for i, f in enumerate([2093, 2637, 2349, 2794, 3136])])
    s["purchase"] = place([(0, bell(1047, .3, 1.3)), (.08, bell(1319, .3, 1.3)), (.16, bell(2093, .8, 1.2)), (.2, bell(2637, .7) * .5)])
    t = t_of(.26)
    buzz = np.tanh(3 * np.sin(TAU * 155 * t)) * .5
    s["denied"] = buzz * np.where((t < .09) | (t > .13), 1, 0) * np.minimum(1, (.26 - t) / .03)
    t = t_of(.3)
    s["card"] = band(noise(t, 11), 300, 3500) * np.sin(np.pi * t / .3) ** 2 * .7 + place([(.12, bell(784, .18, .3) * .6)])[:len(t)]
    return s


# How loud each sound peaks; quiet ones play often.
PEAK = {"tap": .4, "aim_tick": .22, "reel": .28, "release": .5, "miss": .5, "card": .5, "gate": .45,
        "coins": .4, "denied": .3, "boom": .95, "win": .75, "splash": .55}


def write_wav(path, x, channels=1):
    data = (np.clip(x, -1, 1) * 32767).astype("<i2")
    with wave.open(path, "wb") as w:
        w.setnchannels(channels)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())


# ---- Music -----------------------------------------------------------------

NOTES = {n: i for i, n in enumerate(["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"])}


def hz(name):
    return 440 * 2 ** ((NOTES[name[:-1]] + 12 * (int(name[-1]) + 1) - 69) / 12)


class Loop:
    """A stereo loop; notes that ring past the end wrap to the start."""

    def __init__(self, bpm, bars, beats=4):
        self.beat = 60 / bpm
        self.beats = bars * beats
        self.buf = np.zeros((int(self.beats * self.beat * SR), 2))

    def add(self, at_beat, x, level=1.0, pan=0.0):
        i = int(at_beat * self.beat * SR) + np.arange(len(x))
        i %= len(self.buf)
        # np.add.at also handles notes longer than the loop.
        np.add.at(self.buf[:, 0], i, x * level * np.sqrt((1 - pan) / 2))
        np.add.at(self.buf[:, 1], i, x * level * np.sqrt((1 + pan) / 2))

    def echo(self, beats, gain):
        self.buf += np.roll(self.buf, int(beats * self.beat * SR), axis=0)[:, ::-1] * gain


def pluck(f, seconds=1.1, soft=1.0):
    t = t_of(seconds)
    x = sum(np.sin(TAU * f * h * t) / h ** (1.3 * soft) * np.exp(-t * (1 + .7 * h) / (seconds * .55)) for h in range(1, 8))
    return x * np.minimum(t / .003, 1)


def marimba(f, seconds=.7):
    t = t_of(seconds)
    return modes(t, [(f, 1, .22), (f * 3.93, .28, .06), (f * 9.2, .08, .02)]) * np.minimum(t / .002, 1)


def bass(f, seconds=.5):
    t = t_of(seconds)
    return np.tanh(1.4 * (np.sin(TAU * f * t) + .35 * np.sin(TAU * 2 * f * t))) * decay(t, seconds * .5, .008) * np.minimum(1, (seconds - t) / .03)


def pad(fs, seconds):
    t = t_of(seconds)
    env = np.minimum(1, np.minimum(t / .5, (seconds - t) / .7))
    x = sum(np.sin(TAU * f * d * t) + .25 * np.sin(TAU * 2 * f * d * t) for f in fs for d in (.997, 1.003))
    return x * env / len(fs) / 2


def flute(f, seconds):
    t = t_of(seconds)
    env = np.minimum(1, np.minimum(t / .07, np.maximum(0, (seconds - t)) / .12))
    vib = 1 + .006 * np.sin(TAU * 5.2 * t) * np.minimum(t / .4, 1)
    x = sine(f * vib, t) + .22 * sine(2 * f * vib, t) + .06 * sine(3 * f * vib, t)
    return (x + band(noise(t, int(f)), 1500, 5000) * .04) * env


def shaker(seed, length=.05):
    t = t_of(length * 2)
    return band(noise(t, seed), 4500, 12000) * np.exp(-((t - length * .5) / (length * .4)) ** 2)


def kick():
    t = t_of(.25)
    return sine(glide(130, 48, t, .03), t) * decay(t, .08)


def block(f=900):
    t = t_of(.09)
    return modes(t, [(f, 1, .018), (f * 1.51, .5, .012)])


CHORDS = {
    "C": ["C3", "E4", "G4", "C5"], "Am": ["A2", "E4", "A4", "C5"], "F": ["F2", "F4", "A4", "C5"],
    "G": ["G2", "D4", "G4", "B4"], "Em": ["E2", "E4", "G4", "B4"], "Dm": ["D3", "D4", "F4", "A4"],
    "D": ["D3", "D4", "F#4", "A4"], "Bm": ["B2", "D4", "F#4", "B4"], "A": ["A2", "C#4", "E4", "A4"],
    "Gd": ["G2", "D4", "G4", "B4"], "E": ["E2", "E4", "G#4", "B4"],
}


def tune(loop, voice, text, level, step=.5, pan=0.0, start=0):
    """Plays a line of notes, one per [step] beats; '.' rests, '-' holds."""
    at = start
    cells = text.split()
    for i, c in enumerate(cells):
        if c not in ".-":
            hold = 1
            while i + hold < len(cells) and cells[i + hold] == "-":
                hold += 1
            loop.add(at, voice(hz(c), hold * step * loop.beat), level, pan)
        at += step


def menu():
    m = Loop(104, 16)
    prog = ["C", "Am", "F", "G", "C", "Em", "F", "G"] * 2
    for bar, name in enumerate(prog):
        root, *up = [hz(n) for n in CHORDS[name]]
        for b in (0, 2):
            m.add(bar * 4 + b, bass(root if b == 0 else root * 1.5, .6), .5)
        for i, off in enumerate((0, 1, 1.5, 2.5, 3, 3.5)):
            m.add(bar * 4 + off, pluck(up[i % 3], .9), .16, -.35)
        for e in range(8):
            m.add(bar * 4 + e / 2, shaker(40 + e), .16 if e % 2 else .07, .4)
        m.add(bar * 4, kick(), .5)
        m.add(bar * 4 + 2, kick(), .35)
    line = ("E5 . G5 . C5 . D5 E5 C5 . A4 . E5 . . . F5 . A5 . G5 F5 E5 . D5 . G5 . D5 . . . "
            "E5 . G5 . C6 . G5 . B5 . G5 . E5 . . . A5 . G5 . F5 . E5 . D5 E5 D5 . G4 . . . ")
    tune(m, lambda f, _: marimba(f), line, .34, pan=.15)
    tune(m, lambda f, _: marimba(f), line, .30, pan=.15, start=32)
    tune(m, lambda f, _: marimba(f * 2), line, .07, pan=-.3, start=32)
    m.echo(.75, .14)
    return m


def workshop():
    m = Loop(112, 16)
    prog = ["G", "G", "C", "G", "Em", "C", "D", "G"] * 2
    for bar, name in enumerate(prog):
        root, *up = [hz(n) for n in CHORDS[name]]
        for off, k in ((0, 1), (1.5, 1), (2, 1.5), (3.5, 1.5)):
            m.add(bar * 4 + off, bass(root * k, .35), .5)
        for off in (1, 3):
            for j, f in enumerate(up):
                m.add(bar * 4 + off + j * .02, pluck(f, .45, 1.2), .13, -.3)
        # The workshop ticks: a clock and a small hammer.
        for b in range(4):
            m.add(bar * 4 + b, block(1250 if b % 2 else 980), .13, .5)
        m.add(bar * 4 + 2.5, block(640), .16, -.5)
        m.add(bar * 4, kick(), .45)
        for e in range(8):
            m.add(bar * 4 + e / 2, shaker(60 + e), .1 if e % 2 else .04, .3)
    line = (". . D5 G5 . B5 . G5 A5 . G5 . D5 . . . . . E5 G5 . C6 . G5 B5 . A5 . G5 . . . "
            ". . B4 E5 . G5 . E5 G5 . E5 . C5 . . . . . D5 F#5 . A5 . F#5 G5 . . . . . . . ")
    tune(m, lambda f, _: marimba(f), line, .30, pan=.2)
    tune(m, lambda f, _: pluck(f, .7), line, .2, pan=.2, start=32)
    m.echo(.75, .12)
    return m


def forest():
    m = Loop(88, 16)
    prog = ["D", "Bm", "Gd", "A", "D", "Gd", "Bm", "A"] * 2
    for bar, name in enumerate(prog):
        root, *up = [hz(n) for n in CHORDS[name]]
        m.add(bar * 4, pad([root * 2, *up[:2]], 4 * m.beat + .7), .16)
        m.add(bar * 4, bass(root, 1.6), .32)
        for i, k in enumerate((0, 1, 2, 1, 2, 0, 1, 2)):
            m.add(bar * 4 + i / 2, pluck(up[k] * (2 if i in (4, 7) else 1), 1.6, .95), .13, -.4 + .1 * i)
        m.add(bar * 4 + 2, shaker(80, .09), .06, .5)
    line = ("A5 - - F#5 - - E5 - F#5 - - - - . . . D5 - - E5 - - B4 - A4 - - - - . . . "
            "A5 - - B5 - - A5 - G5 - - F#5 - - D5 - F#5 - - E5 - D5 - - E5 - - - - . . . ")
    tune(m, flute, line, .15, pan=.1)
    tune(m, flute, line, .13, pan=.1, start=32)
    t = t_of(.12)
    for i, (at, f) in enumerate([(6.5, 3300), (6.9, 3700), (7.15, 3500), (22.4, 4100), (22.7, 3900), (38.5, 3300),
                                 (38.9, 3700), (51.2, 4100), (51.5, 4300), (51.75, 4100)]):
        m.add(at, sine(f + 500 * np.sin(TAU * 9 * t), t) * np.sin(np.pi * t / .12) ** 2, .035, .7 if i % 2 else -.6)
    m.echo(1, .2)
    return m


def factory():
    m = Loop(120, 16)
    prog = ["Am", "Am", "F", "G", "Am", "Dm", "E", "Am"] * 2
    for bar, name in enumerate(prog):
        root, *up = [hz(n) for n in CHORDS[name]]
        for e in range(8):
            m.add(bar * 4 + e / 2, bass(root * (2 if e in (3, 6) else 1), .22), .42)
        for b in range(4):
            m.add(bar * 4 + b, kick(), .5 if b % 2 == 0 else .25)
        # Pistons and pipes.
        t = t_of(.35)
        hiss = band(noise(t, 90), 3000, 9000) * decay(t, .07, .02)
        m.add(bar * 4 + 1, hiss, .12, .5)
        m.add(bar * 4 + 3, hiss, .12, -.5)
        clang = modes(t, [(523, .7, .1), (1247, .5, .08), (2210, .25, .05)])
        m.add(bar * 4 + 1.5, clang, .07, .6)
        m.add(bar * 4 + 3.75, clang, .05, -.6)
        for j, f in enumerate(up):
            m.add(bar * 4 + (0, 1.5, 3)[j], pluck(f, .5, 1.1), .14, -.3 + .3 * j)
    line = ("A4 . C5 . E5 . D5 C5 A4 . . . E4 . G4 . F4 . A4 . C5 . B4 A4 G4 . B4 . D5 . . . "
            "E5 . D5 . C5 . A4 . F5 . E5 . D5 . . . E5 . G#4 . B4 . E5 . A4 . . . . . . . ")
    tune(m, lambda f, _: marimba(f), line, .30, pan=-.1)
    tune(m, lambda f, _: pluck(f, .6), line, .2, pan=-.1, start=32)
    tune(m, lambda f, _: marimba(f * 2), line, .08, pan=.4, start=32)
    m.echo(.75, .12)
    return m


SONGS = {"menu": menu, "workshop": workshop, "forest": forest, "factory": factory}


def main():
    only = set(sys.argv[sys.argv.index("--only") + 1].split(",")) if "--only" in sys.argv else None
    os.makedirs(SFX, exist_ok=True)
    os.makedirs(MUSIC, exist_ok=True)
    for name, x in make_sfx().items():
        if only and name not in only:
            continue
        x = x * PEAK.get(name, .65) / np.max(np.abs(x))
        if name != "reel":
            fade = min(len(x), int(.01 * SR))
            x[-fade:] *= np.linspace(1, 0, fade)
            loud = np.nonzero(np.abs(x) > 1e-3)[0]
            x = x[:loud[-1] + 1]
        write_wav(os.path.join(SFX, name + ".wav"), x)
    for name, song in SONGS.items():
        if only and name not in only:
            continue
        x = song().buf
        # Music sits well under the effects.
        x = np.tanh(x * .16 / np.sqrt(np.mean(x ** 2)) * 1.1) / 1.1
        with tempfile.TemporaryDirectory() as d:
            wav = os.path.join(d, "loop.wav")
            write_wav(wav, x.ravel(), channels=2)
            subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", wav, "-c:a", "aac", "-b:a", "96k",
                            "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact",
                            os.path.join(MUSIC, name + ".m4a")], check=True)
    print("##AUDIO done")


if __name__ == "__main__":
    main()
