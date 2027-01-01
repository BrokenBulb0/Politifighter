"""Cut uninterrupted, reviewed speech excerpts without changing pitch or speed.

Editing requires the approved source files named in references/voice.json.
Distribution and verification use only the WAV excerpts. No network access.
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
import struct

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets/audio/sfx"
MANIFEST = ROOT / "references/voice.json"
RATE = 22050


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def samples(ms):
    return (ms * RATE + 500) // 1000


def finish_cut(audio, info):
    """Keep the reviewed recording's gain and remove a following syllable."""
    if "window_end_ms" not in info:
        return audio
    n = samples(info["end_ms"] - info["start_ms"])
    fade = samples(info["trim_fade_ms"])
    assert 1 < fade < n <= len(audio)
    cut = audio[:n]
    for k in range(fade):
        cut[-1-k] = round(cut[-1-k] * (0.5 - 0.5*math.cos(math.pi*k/(fade-1))))
    return cut


def trim(info, path, ffmpeg):
    if sha(path) != info["original_sha256"]:
        raise ValueError("Unreviewed source file for " + info["sample"])
    # Decode only through the selected passage. No splicing of words. Seeking
    # to a short lead-in lets the filters settle without reading the full show.
    # A reviewed demuxed window may start part way through the source.
    # Keep the public time codes absolute and seek within the local file.
    start = info["start_ms"] - info.get("file_start_ms", 0)
    if start < 0:
        raise ValueError("Cut precedes source window for " + info["sample"])
    lead = 0 if info.get("decode_from_start") else max(0, start // 1000 - 2)
    first = samples(start - lead*1000)
    count = samples(info.get("window_end_ms", info["end_ms"]) - info["start_ms"])
    # Some WebM time bases don't map a seek to zero to the first packet.
    seek = ["-ss", str(lead)] if lead or not info.get("decode_from_start") else []
    raw = subprocess.check_output([ffmpeg, "-nostdin", "-v", "error", *seek,
                                   "-i", str(path), "-vn", "-t", str((first+count)/RATE+.2),
                                   "-af", "highpass=f=105,lowpass=f="+str(info.get("cutoff", 8350)),
                                   "-ac", "1", "-ar", str(RATE), "-f", "s16le", "-"])
    src = array.array("h", raw)
    if sys.byteorder != "little":
        src.byteswap()
    cut = src[first:first+count]
    assert len(cut) == count, (path.name, len(cut), count)
    scale = 29400 / max(map(abs, cut))
    signal = [s * scale for s in cut]
    tail = info.get("fade_ms", 85) / 1000.0
    fade = [.5 - .5 * math.cos(math.pi * min(1, i/(.012*RATE), (count-1-i)/(tail*RATE)))
            for i in range(count)]
    dc = sum(s * a for s, a in zip(signal, fade)) / sum(fade)
    audio = array.array("h", [round((s-dc) * a) for s, a in zip(signal, fade)])
    audio = finish_cut(audio, info)
    if sys.byteorder != "little":
        audio.byteswap()
    dest = OUT / (info["sample"]+".wav")
    with wave.open(str(dest),"wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        stream.writeframes(audio.tobytes())
    info["sha256"] = sha(dest)


def index(entries):
    """Ship the real peaks of each recorded WAV for the in-game player."""
    out = {}
    for speaker, info in entries.items():
        with wave.open(str(OUT / (info["sample"]+".wav")),"rb") as src:
            n = src.getnframes()
            pcm = struct.unpack("<%dh"%n,src.readframes(n))
        count = 74
        peaks = [max(1,round(23*max(map(abs,pcm[i*n//count:(i+1)*n//count]))/32768))
                 for i in range(count)]
        out[speaker] = {k:info[k] for k in ["credit", "label", "rights"]}
        out[speaker].update({"peaks":peaks, "ms":info["end_ms"]-info["start_ms"]})
    return json.dumps(out,ensure_ascii=False,indent=2)+"\n"


PLAYER = ROOT / "data/recordings.json"


def check():
    entries = json.loads(MANIFEST.read_text())
    assert len({e["sample"] for e in entries.values()}) == len(entries)
    for key, info in entries.items():
        dest = OUT / (info["sample"]+".wav")
        assert sha(dest) == info["sha256"] and info["playback_percent"] == 100, key
        assert info["phrase"] and info["credit"] and info["use"] and info["source"].startswith("https://")
        length = info["end_ms"]-info["start_ms"]
        assert 150 < length < 4000
        with wave.open(str(dest),"rb") as src:
            assert src.getparams()[:4] == (1, 2, RATE, samples(length))
    assert index(entries) == PLAYER.read_text(), "Stale audio index"
    print(len(entries),"voice excerpts verified")


if __name__ == "__main__":
    args = argparse.ArgumentParser()
    args.add_argument("--folder", type=Path)
    args.add_argument("--id")
    args.add_argument("--ffmpeg", default="ffmpeg")
    options = args.parse_args()
    if options.folder:
        data = json.loads(MANIFEST.read_text())
        for name in ([options.id] if options.id else data):
            entry = data[name]
            trim(entry, options.folder / entry["file"], options.ffmpeg)
        MANIFEST.write_text(json.dumps(data, indent=2, ensure_ascii=False)+"\n")
        PLAYER.write_text(index(data))
    check()
