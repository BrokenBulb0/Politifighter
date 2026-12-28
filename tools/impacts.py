"""Mix the licensed Hitokage Production melee effects and original transients.

Rebuild using the unmodified fight.7z supplied by the author. The originals
and a 7z reader are not needed at runtime or for the integrity check.
"""
import argparse
import array
import hashlib
import json
import math
from pathlib import Path
import subprocess
import sys
import wave

ROOT = Path(__file__).resolve().parents[1]
DIR = ROOT / "assets/audio/sfx"
MANIFEST = ROOT / "references/impacts.json"
PACK = "1065806c2ef6dab9d09f590411fa090ce74ebb702f6ca28fbe95225546141222"
RATE = 22050
# Duration and sub-bass drop (Hz), then original layers with pitch, gain, offset (ms).
MIX = {
    "hook": (235, 97, ("hit7", 1.03, .93, 0), ("hand4", 1.26, .44, 7)),
    "smash": (369, 68, ("hit7", .78, .82, 0), ("leg2", .93, .53, 2), ("block2", 1.1, .31, 10)),
    "heel": (320, 82, ("leg4", 1.04, .82, 0), ("hit7", .96, .66, 2), ("swish5", 1.08, .32, 4)),
    "low": (244, 104, ("leg1", 1.23, .81, 5), ("hit7", 1.42, .8, 0)),
    "braced": (241, 170, ("block2", 1.29, .87, 0), ("hand4", .9, .51, 0)),
    "clamp": (328, 118, ("grab3", 1.13, .89, 0), ("grab2", 1.21, .53, 54)),
    "ground": (389, 59, ("fall2", 1.02, .74, 0), ("hand2", .68, .46, 2)),
    "step": (156, 136, ("fall2", 1.56, .6, 0), ("swish5", .97, .43, 1)),
    "swing": (175, 0, ("swish3", 1.38, .65, 0), ("woosh2", 1.73, .52, 1)),
    "arc": (206, 0, ("woosh8", 1.14, .83, 0), ("swish5", .96, .49, 12)),
    "gust": (278, 0, ("woosh10", .83, .6, 18), ("swish1", .93, .82, 0))
}


def sha(file):
    return hashlib.sha256(file.read_bytes()).hexdigest()


def decode(file, ffmpeg):
    raw = subprocess.check_output([ffmpeg, "-nostdin", "-v", "error", "-i", str(file),
                                   "-ac", "1", "-ar", str(RATE), "-f", "s16le", "-"])
    vals = array.array("h", raw)
    if sys.byteorder != "little":
        vals.byteswap()
    peak = max(map(abs, vals))
    assert 1024 < peak < 32767
    attack = next(i for i, v in enumerate(vals) if abs(v) > peak*.08)
    return [s/peak for s in vals[max(0,attack-30):]]


def bounce(cache, ms, bass, *layers):
    size = round(RATE*ms/1000)
    result = []
    low = 0.0
    for i in range(size):
        t = i/RATE
        v = 0.0
        if bass:
            angle = math.tau*bass*(t*.58+.017*(1-math.exp(-72*t)))
            v += (.43*math.sin(angle)+.07*math.sin(angle*2.43))*math.exp(-26*t)
        for sample, speed, level, delay in layers:
            data = cache[sample]
            pos = (i-RATE*delay/1000)*speed
            k = int(pos)
            if 0 <= pos < len(data)-1:
                v += (data[k]+(data[k+1]-data[k])*(pos-k))*level
        v = math.tanh(1.62*v)
        low += .012*(v-low)
        result.append(v-low)
    envelope = [min(1,i/17,(size-1-i)/min(1500,size//3)) for i in range(size)]
    mean = sum(x*a for x,a in zip(result,envelope))/sum(envelope)
    shaped = [(x-mean)*a for x,a in zip(result,envelope)]
    gain = 26214/max(map(abs,shaped))
    pcm = array.array("h",(round(x*gain) for x in shaped))
    if sys.byteorder != "little":
        pcm.byteswap()
    return pcm.tobytes()


def build(pack, folder, ffmpeg):
    if sha(pack) != PACK:
        raise ValueError("Unexpected fight.7z")
    required = sorted({layer[0] for recipe in MIX.values() for layer in recipe[2:]})
    cache = {key:decode(folder/(key+".ogg"), ffmpeg) for key in required}
    for key, recipe in MIX.items():
        data = bounce(cache,*recipe)
        with wave.open(str(DIR/(key+".wav")), "wb") as w:
            w.setparams((1,2,RATE,0,"NONE","not compressed"))
            w.writeframes(data)
    info = {"archive":PACK, "clip":"https://www.youtube.com/watch?v=aEbTfF_3QB4",
            "source":"https://hitokageproduction.com/files/stockSounds/fight.7z",
            "license":"https://hitokageproduction.com/stock/audio",
            "credits":"Hitokage Production · Melee fight, 2017",
            "samples":{n:sha(folder/(n+".ogg")) for n in required},
            "mix":{n:sha(DIR/(n+".wav")) for n in MIX}}
    MANIFEST.write_text(json.dumps(info, indent=2, ensure_ascii=False)+"\n")


def check():
    info = json.loads(MANIFEST.read_text())
    assert info["archive"] == PACK and set(info["mix"]) == set(MIX)
    for name,mix in MIX.items():
        out = DIR/(name+".wav")
        assert sha(out) == info["mix"][name], name
        assert all(layer[0] in info["samples"] for layer in mix[2:])
        with wave.open(str(out), "rb") as src:
            assert src.getparams()[:4] == (1,2,RATE,round(mix[0]*RATE/1000))
    print(len(MIX), "mixed impact cues verified")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--pack", type=Path)
    parser.add_argument("--samples", type=Path)
    parser.add_argument("--ffmpeg", default="ffmpeg")
    opt = parser.parse_args()
    if opt.pack and opt.samples:
        build(opt.pack, opt.samples, opt.ffmpeg)
    check()
