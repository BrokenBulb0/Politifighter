"""Keep the four editorial move tables in sync with the actual frame data."""
import argparse
import json
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
SITE="https://brokenbulb0.github.io/Politifighter/"
START="<!-- MOVES -->"
END="<!-- /MOVES -->"
COMMANDS=["S","Adelante + S","Atrás + S","Abajo + S","X"]
KEYS=["s0","s1","s2","s3","super"]


def move_table(data,kit,character):
    lines=[START, "| Técnica y ensayo | Táctil | Clásico | Inicio | Activo | Recuperación | Daño base |",
           "|---|---|---|---:|---:|---:|---:|"]
    for i,key in enumerate(KEYS):
        move=dict(zip(data["fields"],kit["specials"][key]))
        title=character["super_move"] if key=="super" else kit["titles"][i]
        cmd=character["super_input"] if key=="super" else character["special_moves"][i]["input"]
        link=f"[{title}]({SITE}?ensayo={kit['id']}-{i+1})"
        values=[link,COMMANDS[i],cmd,*[str(move[k]) for k in ("start","active","recover","damage")]]
        lines.append("| "+" | ".join(values)+" |")
    move=dict(zip(data["fields"],data["normals"]["throw"]))
    title=kit["grapple"]["name"]
    link=f"[{title}]({SITE}?ensayo={kit['id']}-6)"
    timing=" | ".join(str(move[k]) for k in ("start","active","recover","damage"))
    lines.extend([f"| {link} | P + K o A | P + K | {timing} |","",kit["grapple"]["hint"],
                  f"[Atrás + agarre]({SITE}?ensayo={kit['id']}-7) cambia de lado. "
                  f"[Agarre al contacto]({SITE}?ensayo={kit['id']}-8) permite escapar."])
    return "\n".join(lines+[END])


def main():
    args=argparse.ArgumentParser(description=__doc__)
    args.add_argument("--write",action="store_true",help="regenerate just the tables")
    options=args.parse_args()
    data=json.loads((ROOT/"data/league.json").read_text(encoding="utf8"))
    roster={r["id"]:r for r in json.loads((ROOT/"data/roster.json").read_text(encoding="utf8"))}
    for kit in data["kits"]:
        code=kit["roster_id"]
        dest=ROOT/"assets/fighters"/code/"README.md"
        old=dest.read_text(encoding="utf8")
        if old.count(START)!=1 or old.count(END)!=1:
            raise ValueError("Missing move markers for "+code)
        updated=old[:old.index(START)]+move_table(data,kit,roster[code])+old[old.index(END)+len(END):]
        if options.write:
            dest.write_text(updated,encoding="utf8")
        elif old!=updated:
            raise SystemExit("Outdated moves for "+code+". Run python3 tools/movebook.py --write")
    print("Synchronized move tables:",len(data["kits"])*(len(KEYS)+1),"techniques")


if __name__=="__main__":
    main()
