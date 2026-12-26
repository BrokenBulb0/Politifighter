"""Original POLITIFIGHTER display font. Rebuild with fonttools 4.59.2.

A 10-row pixel alphabet. Each hex number is one scanline, leftmost pixel
is the high bit. Keep the TTF in source control. Players need no font tools.
"""
from pathlib import Path
import unicodedata
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen

DEST = Path(__file__).resolve().parents[1]/"assets/ui/Cabildo.ttf"
ROWS = """
A 7 1e 3f 73 63 63 7f 7f 63 63 63
B 7 7e 7f 63 63 7e 7f 63 63 7f 7e
C 7 1f 3f 70 60 60 60 60 70 3f 1f
D 7 7c 7e 67 63 63 63 63 67 7e 7c
E 6 3f 3f 30 30 3e 3e 30 30 3f 3f
F 6 3f 3f 30 30 3e 3e 30 30 30 30
G 7 1f 3f 70 60 6f 6f 63 73 3f 1f
H 7 63 63 63 63 7f 7f 63 63 63 63
I 4 f f 6 6 6 6 6 6 f f
J 6 0f 0f 03 03 03 03 03 23 3f 1e
K 7 63 63 66 6e 7c 7c 6e 66 63 63
L 6 30 30 30 30 30 30 30 30 3f 3f
M 9 183 1c7 1c7 1ef 1bb 1bb 193 183 183 183
N 7 63 73 73 7b 7b 6f 6f 67 67 63
O 7 3e 7f 63 63 63 63 63 63 7f 3e
P 7 7e 7f 63 63 63 7f 7e 60 60 60
Q 7 3e 7f 63 63 63 63 6b 67 7e 3b
R 7 7e 7f 63 63 63 7f 7e 66 63 63
S 7 3f 7f 60 70 3e 1f 07 03 7f 7e
T 7 7f 7f 1c 1c 1c 1c 1c 1c 1c 1c
U 7 63 63 63 63 63 63 63 63 7f 3e
V 7 63 63 63 63 63 63 36 36 1c 1c
W 9 183 183 183 193 193 1bb 1bb 1ef ee c6
X 7 63 63 36 36 1c 1c 36 36 63 63
Y 7 63 63 63 36 36 1c 1c 1c 1c 1c
Z 7 7f 7f 07 0e 1c 38 70 60 7f 7f
0 7 3e 7f 63 67 6b 73 63 63 7f 3e
1 5 06 0e 1e 16 06 06 06 06 1f 1f
2 7 7e 7f 03 03 0f 3e 78 60 7f 7f
3 7 7e 7f 03 03 1e 1f 03 03 7f 7e
4 7 0e 1e 36 66 66 66 7f 7f 06 06
5 7 7f 7f 60 60 7e 7f 03 03 7f 7e
6 7 1e 3e 70 60 7e 7f 63 63 7f 3e
7 7 7f 7f 03 07 0e 0c 1c 18 18 18
8 7 3e 7f 63 63 3e 7f 63 63 7f 3e
9 7 3e 7f 63 63 7f 3f 03 07 3e 3c
¡ 3 7 7 0 0 2 2 7 7 7 7
! 3 7 7 7 7 2 2 0 0 7 7
? 7 3e 7f 63 07 0e 1c 18 00 18 18
¿ 7 0c 0c 00 0c 1c 38 70 63 7f 3e
. 2 0 0 0 0 0 0 0 0 3 3
, 3 0 0 0 0 0 0 0 6 6 2 6
: 2 0 0 3 3 0 0 0 3 3 0
/ 6 03 03 06 06 0c 0c 18 18 30 30
- 5 0 0 0 0 1f 1f 0 0 0 0
+ 6 0 0 0c 0c 3f 3f 0c 0c 0 0
× 6 0 0 33 1e 0c 0c 1e 33 0 0
% 9 c3 c3 06 0c 18 30 60 c0 183 183
· 3 0 0 0 0 7 7 0 0 0 0
• 4 0 0 0 6 f f 6 0 0 0
‹ 5 0 3 6 c 18 18 c 6 3 0
› 5 0 18 c 6 3 3 6 c 18 0
◆ 7 0 08 1c 3e 7f 7f 3e 1c 08 0
( 4 3 7 6 c c c c 6 7 3
) 4 c e 6 3 3 3 3 6 e c
' 2 3 3 3 0 0 0 0 0 0 0
"""
FORMS = {
    " ": (3, [0]*10)
}
for spec in ROWS.strip().splitlines():
    name, wide, *row = spec.split()
    width = int(wide)
    rows = [int(hexd,16) for hexd in row]
    assert max(rows) < 2**width and len(rows) >= 10
    FORMS[name] = (width,rows)
for mark in ("–","—","−"):
    FORMS[mark] = FORMS["-"]

def pixels(name):
    parts = unicodedata.normalize("NFD",name)
    wide, rows = FORMS[parts[0]]
    pts = {(x,y) for y,row in enumerate(rows) for x in range(wide) if row & (1<<(wide-1-x))}
    if len(parts)>1:
        accents = {"́":("  ##"," ## "), "̀":("##  "," ## "), "̈":("## ##","## ##"),
                   "̂":(" ## ","#  #"), "̃":(" ## #","# ## "),"̧":("  # "," ## ")}
        key = parts[1]
        pattern = accents[key]
        for y,row in enumerate(pattern):
            for x,cell in enumerate(row):
                if cell=="#":
                    pts.add((x+(wide-len(row))//2,y+(10 if key=="̧" else -3)))
    return wide,pts

def glyph(points):
    # Walk only exposed edges so adjacent tiles have no seams at any DPI.
    edges = set()
    headings = [(1,0),(0,1),(-1,0),(0,-1)]
    for x,y in points:
        for i,(u,v) in enumerate(((x,y),(x+1,y),(x+1,y+1),(x,y+1))):
            dx,dy = headings[i]
            opposite = (u+dx,v+dy,(i+2)%4)
            if opposite in edges:
                edges.remove(opposite)
            else:
                edges.add((u,v,i))
    pen = TTGlyphPen(None)
    while edges:
        start = min(edges)
        x,y,d = start
        path = []
        while True:
            edges.remove((x,y,d))
            path.append((x,y,d))
            dx,dy = headings[d]
            x,y = x+dx,y+dy
            if (x,y) == start[:2]:
                break
            d = next((d+s)%4 for s in (1,0,-1) if (x,y,(d+s)%4) in edges)
        corners = [(x*95 + (10-y)*15, (10-y)*100) for i,(x,y,d) in enumerate(path) if d!=path[i-1][2]]
        pen.moveTo(corners[0])
        for corner in corners[1:]:
            pen.lineTo(corner)
        pen.closePath()
    return pen.glyph()

def build(path):
    builder = FontBuilder(1200,isTTF=True)
    letters = "".join(FORMS)+"ÁÉÍÓÚÜÑÂÊÎÔÛÀÈÌÒÙÃÕÇËÏ"
    cmap = {ord(c):"uni%04X"%ord(c) for c in letters}
    shapes = {".notdef":glyph(pixels("?")[1])}
    advances = {".notdef":(800,0)}
    for c in letters:
        w,points = pixels(c)
        key = cmap[ord(c)]
        shapes[key] = glyph(points)
        lsb = min([x*95+(9-y)*15 for x,y in points] or [0])
        advances[key] = (w*95+123,lsb)
    builder.setupGlyphOrder(list(shapes))
    builder.setupCharacterMap(cmap)
    builder.setupGlyf(shapes)
    builder.setupHorizontalMetrics(advances)
    builder.setupHorizontalHeader(ascent=1150,descent=-150,lineGap=0)
    builder.setupNameTable({"familyName":"Cabildo PF","styleName":"Regular","fullName":"Cabildo PF",
        "uniqueFontIdentifier":"Politifighter-CabildoPF-1.0","psName":"CabildoPF","version":"Version 1.0"})
    builder.setupOS2(sTypoAscender=1150,sTypoDescender=-150,sTypoLineGap=0,
        usWinAscent=1300,usWinDescent=200,sCapHeight=1000,sxHeight=850,usWeightClass=400)
    builder.setupPost()
    builder.font["head"].created = builder.font["head"].modified = 3849552000
    builder.font.recalcTimestamp = False
    builder.save(path)
    print(path.name, len(shapes), "glyphs", path.stat().st_size, "bytes")

if __name__=="__main__":
    build(DEST)
