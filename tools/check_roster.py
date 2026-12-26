"""Chequeos estructurales del catálogo editorial. No certifica hechos ni permisos."""
from collections import Counter
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
ISOS = set("ARG ATG BHS BLZ BOL BRA BRB CAN CHL COL CRI CUB DMA DOM ECU GRD GTM GUY HND HTI JAM KNA LCA MEX NIC PAN PER PRY SLV SUR TTO URY USA VCT VEN".split())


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
    assert {k["roster_id"] for k in kits} == {"arg-1","ecu-1","ecu-2","ecu-3"}
    for kit in kits:
        row = next(r for r in rows if r["id"] == kit["roster_id"])
        assert row["name"].upper() == kit["name"] and row["alias"] == kit["alias"]
        assert row["country"] == kit["country"] and row["super_move"].upper() == kit["titles"][4]
        assert [m["name"] for m in row["special_moves"]] == kit["titles"][:4]
        assert [m["input"] for m in row["special_moves"]] == ["236P","214P","214K","623P"]
        assert row["super_input"] == "236236P"
        assert (ROOT / "assets/fighters" / row["id"] / "portrait.png").is_file()
    return counts


if __name__ == "__main__":
    roster = json.loads((ROOT / "data/roster.json").read_text(encoding="utf8"))
    countries = validate(roster)
    print(f"Catálogo válido · {len(countries)} países · {len(roster)} fichas · Ecuador {countries['ECU']}")
