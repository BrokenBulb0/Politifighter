"""Build short, non-musical UI and mechanical feedback sounds for both adapters."""
import math
import random
import sys
import wave
from pathlib import Path

FOLDER = Path(__file__).resolve().parents[1] / "assets/audio/sfx"
RATE = 22050
# duration, initial Hz, final Hz, noise gain, waveform bite, envelope decay
CUES = {
    "menu": (.054, 730, 490, .05, .15, 5),
    "ok": (.17, 480, 1130, .02, .15, 4),
    "pause": (.17, 630, 211, .06, .1, 4),
    "start": (.38, 110, 680, .2, .15, 3),
    "fight": (.42, 430, 63, .86, .6, 5),
    "jump": (.17, 97, 514, .61, .08, 3),
    "dash": (.145, 180, 76, .97, .04, 4),
    "hit": (.22, 196, 33, .94, .61, 8),
    "block": (.19, 849, 216, .72, .81, 8),
    "parry": (.36, 1140, 1820, .63, .3, 8),
    "tech": (.19, 705, 95, .85, .44, 5),
    "power": (.32, 188, 670, .23, .65, 3),
    "super": (.73, 79, 795, .36, .5, 1.4),
    "round_end": (.64, 212, 39, .62, .66, 4),
    "win": (.72, 420, 855, .11, .57, 4),
}


def generate(name, spec):
    duration, low, high, noise, bite, decay = spec
    n = int(duration * RATE)
    rng = random.Random(name)
    data = bytearray()
    phase, filtered = 0.0, 0.0
    for i in range(n):
        t = i / RATE
        u = i / n
        freq = high + (low - high) * (1.0 - u) ** 6
        phase += freq * math.tau / RATE
        if name in ("power", "super"):
            phase += .02 * math.sin(164*t)
        env = min(t*800, 1) * math.exp(-u*decay) * min((1-u)*14, 1)
        raw = rng.uniform(-1, 1)
        filtered = filtered*.74 + raw*.26
        crack = raw * math.exp(-t*63) + filtered * 1.45
        body = math.sin(phase) + bite * math.sin(phase*2.36 + .3)
        pulse = (.70 * body + noise*crack) * env
        if name == "hit":
            pulse += .5*math.sin(phase*.48)*env
        data.append(max(0, min(254, round(127 + 117*math.tanh(pulse)))))
    return bytes(data)


def build(check=False):
    for name, spec in CUES.items():
        samples = generate(name, spec)
        file = str(FOLDER / (name + ".wav"))
        if check:
            # Different Python releases add a RIFF pad byte after odd-sized
            # data chunks. Check all PCM samples and declared format, not the pad.
            with wave.open(file, "rb") as src:
                if src.getparams()[:4] != (1, 1, RATE, len(samples)):
                    raise ValueError("Unexpected PCM format for "+name)
                if src.readframes(src.getnframes()) != samples:
                    raise ValueError("Changed PCM samples for "+name)
        else:
            with wave.open(file, "wb") as out:
                out.setparams((1, 1, RATE, 0, "NONE", "not compressed"))
                out.writeframes(samples)
    print(len(CUES), "PCM cues", "verified" if check else "written")


if __name__ == "__main__":
    import foley
    build("--check" in sys.argv)
    foley.build("--check" in sys.argv)
    import impacts
    impacts.check()
    import voice_clip
    voice_clip.check()
