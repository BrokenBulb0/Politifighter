"""Trim a licensed spoken shout. Only the first uninterrupted call is kept.

An authorized source file is needed for editing. Integrity tests use the
distributed WAV and manifest alone. This script never downloads anything.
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
OUT = ROOT / "assets/audio/sfx/ahora.wav"
MANIFEST = ROOT / "references/voice.json"
ORIGINAL = "d8833b3da0c707991f993a196a748e3905af64fd46cf38482a81a4fabc2ffa1a"
START, END = 180, 1590
RATE = 22050
COUNT = ((END - START) * RATE + 500) // 1000


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def trim(path, ffmpeg):
    if sha(path) != ORIGINAL:
        raise ValueError("Expected the reviewed recording of ¡Y ahora!")
    raw = subprocess.check_output([ffmpeg, "-nostdin", "-v", "error", "-i", str(path),
                                   "-af", "highpass=f=105,lowpass=f=8350",
                                   "-ac", "1", "-ar", str(RATE), "-f", "s16le", "-"])
    src = array.array("h", raw)
    if sys.byteorder != "little":
        src.byteswap()
    first = round(START * RATE / 1000)
    cut = src[first:first+COUNT]
    assert len(cut) == COUNT
    # Smooth gates retain the natural onset, consonants and pitch of the shout.
    scale = 29400 / max(map(abs, cut))
    signal = [s * scale for s in cut]
    fade = [.5 - .5 * math.cos(math.pi * min(1, i/(.012*RATE), (COUNT-1-i)/(.18*RATE)))
            for i in range(COUNT)]
    dc = sum(s * a for s, a in zip(signal, fade)) / sum(fade)
    audio = array.array("h", [round((s-dc) * a) for s, a in zip(signal, fade)])
    if sys.byteorder != "little":
        audio.byteswap()
    with wave.open(str(OUT),"wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        stream.writeframes(audio.tobytes())
    manifest = {
        "title":"Y ahora Abdala Bucaram",
        "source":"https://tuna.voicemod.net/sound/ea2cb320-c5f8-411d-b42b-0372b940a512",
        "credit":"ParametricPhaserSquare7972 (publicación del recorte)",
        "use":"Fragmento de voz para la técnica ¡Y ahora! Autorización comunicada por el responsable del proyecto. No se concede licencia adicional.",
        "context":"https://www.larepublica.ec/blog/2017/06/17/cientos-personas-acuden-mitin-politico-abdala-bucaram/",
        "original_sha256":ORIGINAL, "start_ms":START, "end_ms":END, "playback_percent":100,
        "sha256":sha(OUT)
    }
    MANIFEST.write_text(json.dumps(manifest, indent=2, ensure_ascii=False)+"\n")


def check():
    info = json.loads(MANIFEST.read_text())
    assert (info["original_sha256"], info["start_ms"], info["end_ms"]) == (ORIGINAL, START, END)
    assert sha(OUT) == info["sha256"] and info["playback_percent"] == 100
    with wave.open(str(OUT),"rb") as src:
        assert src.getparams()[:4] == (1, 2, RATE, COUNT)
    print("Recorded call ·",END-START,"ms · first shout verified")


if __name__ == "__main__":
    args = argparse.ArgumentParser()
    args.add_argument("--source", type=Path)
    args.add_argument("--ffmpeg", default="ffmpeg")
    options = args.parse_args()
    if options.source:
        trim(options.source, options.ffmpeg)
    check()
