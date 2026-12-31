"""Chequeos estructurales del catálogo editorial. No certifica hechos ni permisos."""
from collections import Counter
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
ISOS = set("ARG ATG BHS BLZ BOL BRA BRB CAN CHL COL CRI CUB DMA DOM ECU GRD GTM GUY HND HTI JAM KNA LCA MEX NIC PAN PER PRY SLV SUR TTO URY USA VCT VEN".split())


SOUTH = set("ARG BOL BRA CHL COL ECU GUY PER PRY SUR URY VEN".split())


def validate(rows):
    assert len(rows) == 71
    counts = Counter(row["iso3"] for row in rows)
    assert set(counts) == ISOS and len(counts) == 35
    assert counts["ECU"] == 3 and min(counts.values()) >= 2
    for field in ("id", "name"):
        assert len({r[field].strip().casefold() for r in rows}) == 71, field
    assert len({(r["iso3"], r["country"]) for r in rows}) == 35
    assert len({r["country"] for r in rows}) == 35
    for r in rows:
        assert re.fullmatch(r["iso3"].lower() + r"-[1-3]", r["id"])
        assert len(set(r["normal_moves"])) >= 8
        cmds = [m["input"] for m in r["special_moves"]] + [r["super_input"]]
        assert len(cmds) >= 4 and len(set(cmds)) == len(cmds)
        assert all(re.fullmatch("[1-9]+[PK]", cmd) for cmd in cmds), r["name"]
        assert r["visual_requirements"]["likeness_required"]
        assert (ROOT / "assets/fighters" / r["id"] / "README.md").is_file()
        assert (ROOT / "assets/stages" / r["iso3"].lower() / "README.md").is_file()
    kits = json.loads((ROOT / "data/league.json").read_text(encoding="utf8"))["kits"]
    assert len(kits) == 25
    assert {k["roster_id"] for k in kits} == {r["id"] for r in rows if r["iso3"] in SOUTH}
    assert len({k["id"] for k in kits}) == len({k["timbre"] for k in kits}) == len(kits)
    atlas = json.loads((ROOT / "data/atlas.json").read_text(encoding="utf8"))
    motions = json.loads((ROOT / "data/motions.json").read_text(encoding="utf8"))
    assert set(motions) == {kit["id"] for kit in kits[2:]}
    recordings = json.loads((ROOT / "references/voice.json").read_text(encoding="utf8"))
    assert {k["id"] for k in kits if k.get("voice")} == set(recordings)
    assert [k["id"] for k in kits[:4]] == ["bucaram", "milei", "correa", "moreno"]
    tags = set()
    for kit in kits:
        row = next(r for r in rows if r["id"] == kit["roster_id"])
        assert row["name"].upper() == kit["name"] and row["alias"] == kit["alias"]
        assert row["country"] == kit["country"] and row["super_move"].upper() == kit["titles"][4]
        assert [m["name"] for m in row["special_moves"]] == kit["titles"][:4]
        assert [m["input"] for m in row["special_moves"]] == ["236P","214P","214K","623P"]
        assert row["super_input"] == "236236P"
        assert (ROOT / "assets/fighters" / kit["roster_id"] / "combate.png").is_file()
        if kit["id"] not in ("bucaram", "milei"):
            motion = motions[kit["id"]]
            assert motion["code"] == kit["roster_id"] and len(motion["tips"]) == 20
            assert len(motion["poses"]) == 4 and all(0 <= n < 20 for n in motion["poses"])
        faces = atlas[kit["id"]]
        if "sheet" in faces:
            assert (ROOT / "assets/fighters/sur" / (faces["sheet"] + ".png")).is_file()
            assert len(faces["face"]) == 4 and faces["face"][2] == faces["face"][3]
            assert 0 <= kit["foe"] < len(kits) and kits[kit["foe"]]["id"] != kit["id"]
            assert len(kit["poses"]) == 5 and all(0 <= p < 16 for p in kit["poses"])
        else:
            assert (ROOT / "assets/fighters" / row["id"] / "portrait.png").is_file()
        assert len(kit["episodes"]) == 3 and len(kit["strategy"]) == 3
        if "voice" in kit:
            info = recordings[kit["id"]]
            assert kit["voice"] == info["sample"] and kit["phrase"] == info["phrase"]
            assert kit["phrase_frames"] == ((info["end_ms"] - info["start_ms"])*60+999)//1000
        assert list(kit["specials"]) == ["s0","s1","s2","s3","super"]
        for key, move in kit["specials"].items():
            assert len(move) == 14 and move[12] not in tags, (kit["id"], move)
            tags.add(move[12])
            assert 0 < move[0] and 0 < move[1] and move[5] < move[6]
            mod = kit.get("mod", {}).get(key, {})
            beats = mod.get("beats", [1])
            assert sorted(set(beats)) == beats and beats[0] == 1 and beats[-1] <= move[1]
            assert "shot" not in mod or key == "s0"
            assert not mod.get("reply") or (move[11] == "none" and move[0] <= 5)
    return counts


if __name__ == "__main__":
    roster = json.loads((ROOT / "data/roster.json").read_text(encoding="utf8"))
    countries = validate(roster)
    print(f"Catálogo válido · {len(countries)} países · {len(roster)} fichas · Ecuador {countries['ECU']}")
