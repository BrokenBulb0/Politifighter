"""Original non-musical arcade effects. Deterministic mono PCM at 22.05 kHz.

No speech, musical samples, tracks or recordings. The unit impulse generators
model friction, resonant materials, motor teeth and short air transients.
"""
import array
import json
import math
import random
import sys
import wave
from pathlib import Path

RATE = 22050
TAU = math.tau
PATH = Path(__file__).resolve().parents[1]/"assets/audio/sfx"


class Field:
    def __init__(self, name, length):
        self.rng = random.Random("PF-foley-v1-"+name)
        self.data = [0.0] * int(length*RATE)

    def place(self, at, duration, amp, sound, attack=.004, decay=2.4):
        start = int(at*RATE)
        n = min(len(self.data)-start, int(duration*RATE))
        for i in range(n):
            t = i/RATE
            u = i/n
            env = min(1.0, t/attack)*math.exp(-decay*u)*min(1.0, (1-u)*10)
            self.data[start+i] += amp*env*sound(t, u)

    def air(self, at, dur, level, low, high, attack=.01, decay=2.4, flutter=0):
        # Difference of two one-pole filters, sweep with an irregular pressure envelope.
        lo = hi = 0
        a = 1-math.exp(-TAU*low/RATE)
        b = 1-math.exp(-TAU*high/RATE)
        def noise(t, u):
            nonlocal lo, hi
            x = self.rng.uniform(-1, 1)
            lo += a*(x-lo)
            hi += b*(x-hi)
            gate = 1 if not flutter else .62+.38*math.sin(TAU*flutter*t+1.3*math.sin(t*9))
            return (hi-lo)*gate
        self.place(at, dur, level, noise, attack, decay)

    def bend(self, at, dur, level, f1, f2, attack=.003, decay=3.0, mod=0, grit=0):
        phase = self.rng.random()
        def sweep(t, u):
            nonlocal phase
            hz = (f1-f2)*(1-u)**2+f2
            phase += hz*(1+mod*math.sin(t*38)+grit*self.rng.uniform(-1,1))/RATE
            return math.sin(TAU*phase)
        self.place(at, dur, level, sweep, attack, decay)

    def latch(self, t, base=680, amp=1, time=.13):
        self.air(t, time*.34, amp, 500, 7200, .0007, 8)
        for ratio, level in [(1,.29),(2.34,.23),(3.82,.09),(5.43,.057)]:
            if base*ratio < 9000:
                self.bend(t, time, amp*level, base*ratio*1.06, base*ratio, .0008, 6.8, .006, .004)
        self.bend(t, time*.89, .31*amp, base*.32, base*.18, .001, 6.9)

    def thump(self, t, level=1, duration=.25):
        self.bend(t, duration, .65*level, 171, 39, .002, 6.1, .04, .07)
        self.bend(t, duration*.36, .29*level, 265, 98, .001, 7.8)
        self.air(t, duration*.67, level, 54, 1170, .0011, 6.2)

    def rotor(self, t, dur, level, f0, f1, bite):
        phase = 0
        def shaft(time, u):
            nonlocal phase
            rpm = (f0+(f1-f0)*math.sin(u*2.48))*(1+.031*math.sin(101*time))
            phase += rpm/RATE
            tooth = (phase*5)%1
            grinding = math.tanh((.21-tooth)*12)+.56
            engine = math.sin(TAU*phase)+.42*math.sin(2.07*TAU*phase)
            return .36*engine+bite*(grinding*.4+.24*math.sin(phase*9*TAU))+.12*self.rng.uniform(-1,1)
        self.place(t,dur,level,shaft,.012,.75)
        self.air(t,dur,level*bite*.6,2600,7400,.023,1.1,21)

    def room(self, rate=.16):
        for secs,amp in [(.023,rate),(.051,rate*.63),(.087,rate*.48),(.133,rate*.25)]:
            n = int(secs*RATE)
            for i in range(n,len(self.data)):
                self.data[i] += self.data[i-n]*amp

    def pcm(self):
        # Remove DC, saturate transient peaks gently and fade to actual digital silence.
        low = 0
        shaped = []
        for i,x in enumerate(self.data):
            # A toothed wheel is intentionally asymmetric. Filter after
            # saturation so compression cannot put its DC component back.
            compressed = math.tanh(x*1.26)
            low += .006*(compressed-low)
            v = compressed-low
            shaped.append(v*min(1,i/18,(len(self.data)-1-i)/390))
        # Correct the remaining offset from the short end fade without
        # making a step at the edges. High-pass overshoot is normalized here.
        window = [min(1, i/64, (len(shaped)-1-i)/390) for i in range(len(shaped))]
        offset = sum(shaped)/sum(window)
        shaped = [v-offset*w for v,w in zip(shaped,window)]
        peak = max(map(abs,shaped))
        assert math.isfinite(peak) and .01 < peak < 2
        gain = min(1.95, .84/peak)
        pcm = array.array("h",(round(v*gain*32767) for v in shaped))
        if sys.byteorder!="little":
            pcm.byteswap()
        return pcm.tobytes()


# Theatrical footwork, feedback whistle and a PA blast.
def stage(name):
    f = Field(name, 1.06 if name=="wave" else .53)
    if name=="dance":
        for t,b in [(0,320),(.074,454),(.194,269)]:
            f.thump(t,.57,.137)
            f.latch(t+.006,b,.74,.089)
            f.air(t,.102,.58,620,5300,.013,3)
    elif name=="slide":
        f.air(0,.39,1,310,5800,.048,2.1,27)
        f.bend(.009,.34,.25,614,98,.04,2.5,.12,.32)
        f.thump(.199,.71)
    elif name=="reprise":
        f.bend(0,.33,.39,490,2490,.019,3.5,.048)
        f.air(0,.135,.83,1750,7500)
        f.bend(.13,.35,.28,1560,354,.012,3.7,.047,.02)
        f.room(.32)
    elif name=="lift":
        f.thump(0,.85,.24)
        f.bend(0,.38,.46,108,1430,.009,2.6,.09,.07)
        f.air(.025,.357,1.22,300,5200,.075,2)
        f.latch(.112,713,.51)
    else:
        f.thump(0,1,.46)
        f.air(.004,.98,2.11,92,2700,.046,2.7,18)
        f.bend(0,.88,.53,213,66,.014,2.8,.29,.13)
        f.bend(.013,.59,.22,1223,308,.021,3.4,.18,.23)
        f.room(.25)
    return f


# Chain teeth, paper torn by the pressure wave, accelerating flywheel.
def chain(name):
    f = Field(name, 1.01 if name=="storm" else .51)
    if name=="saw":
        f.rotor(0,.397,1.06,95,225,.82)
        f.thump(.037,.67,.195)
    elif name=="rush":
        f.air(0,.28,1.4,235,4170,.054,2.3)
        for i in range(22):
            f.air(f.rng.random()*.203,.041,.4,3220,8300,.001,4)
        f.rotor(.082,.238,.72,183,103,.64)
    elif name=="vault":
        f.bend(0,.397,.38,150,890,.005,2,.27,.18)
        f.rotor(.02,.277,.73,75,139,.51)
        f.latch(.207,1110,.53)
    elif name=="rake":
        f.latch(0,705,.83)
        f.rotor(.016,.318,1,99,288,.89)
        f.air(.05,.34,1.16,899,6600,.046,3.3,16)
    else:
        f.rotor(0,.77,.79,87,213,.72)
        f.rotor(.116,.65,.54,173,99,.71)
        for t in [0,.126,.217,.32,.487]:
            f.latch(t, f.rng.uniform(670,1230),.47)
        f.thump(.41,.96,.37)
        f.room(.12)
    return f


# Telekinetic sounds use drifting, inharmonic resonances and electrical snaps.
def psychic(name):
    f = Field(name, .88 if name in ("mind","discharge") else .6)
    if name=="orb":
        f.bend(0,.37,.64,845,102,.002,3.2,.12)
        f.bend(.024,.43,.18,1286,1410,.035,3.4,.046)
        f.air(0,.34,.74,170,2720,.009,3.5)
    elif name=="pull":
        f.bend(0,.333,.4,91,712,.227,.7,.1,.067)
        f.air(0,.31,1.1,250,3200,.258,.65,42)
        f.thump(.24,.69)
    elif name=="reflect":
        f.latch(0,1550,.56,.324)
        for k in range(9):
            h = f.rng.uniform(1630,3630)
            f.bend(k*k*.003,.235,.119,h,h*.94,.001,3,.009,.015)
    elif name=="megaphone":
        f.bend(0,.29,.42,1160,188,.002,2.4,.24,.053)
        f.bend(.032,.29,.32,240,1026,.016,2.5,.16,.19)
        f.air(0,.32,.83,902,4600,.014,3.1,32)
    elif name=="mind":
        for i in range(7):
            f.bend(i*.033,.47,.156,110+i*14,690+i*143,.087,1.47,.19,.066)
        f.air(.093,.55,.92,100,1460,.138,1.6,27)
    else:
        f.thump(0,1.1,.49)
        for i in range(28):
            t=f.rng.expovariate(11)
            f.air(min(.36,t),.119,.68,830,8500,.0004,9)
        f.bend(.012,.414,.45,350,66,.005,3.2,.26,.35)
    f.room(.26)
    return f


# Pneumatic and mechanical parts of the fictional mobility platform.
def machine(name):
    f = Field(name, 1.14 if name=="platform" else .58)
    if name=="turbo":
        f.air(0,.4,1.11,64,6340,.055,2.8)
        f.bend(.02,.32,.36,537,86,.013,2.35,.054,.12)
        f.latch(.215,581,.54)
    elif name=="spin":
        f.rotor(0,.43,.67,48,79,.32)
        f.air(.01,.42,1.93,147,3210,.055,1.7,9)
    elif name=="shield":
        f.latch(0,521,.96,.2)
        f.bend(.004,.34,.28,331,84,.005,2.4,.14,.09)
        f.bend(.046,.36,.15,1780,1172,.016,3.8,.017)
    elif name=="hydro":
        f.latch(0,405,.93)
        f.air(.012,.34,1,815,7100,.012,2.46)
        f.latch(.141,657,1)
        f.thump(.15,.73)
    else:
        f.rotor(.152,.549,.68,42,122,.31)
        for t,k in [(0,507),(.062,775),(.218,445),(.336,380)]:
            f.latch(t,k,.89,.18)
        f.air(.28,.55,1,620,5900,.026,2)
        f.thump(.341,1.1,.56)
        f.room()
    return f


# Sparse motion cues from the same events drawn by the stage renderer.
def plaza(name):
    span = {"shutter":.28,"wings":.83,"crowd":1.4,"scooter":1.6,"quito_air":2.7,"mayo_air":2.7}
    f = Field(name,span[name])
    if name=="shutter":
        f.latch(0,877,.41,.059)
        f.latch(.047,1126,.62,.064)
        f.air(.016,.085,.24,785,6470)
    elif name=="wings":
        for i in range(5):
            t = .16*i - i*i*.005
            f.air(t,.095,.74,430,2600,.039,1.6)
            f.air(t+.039,.09,.32,1910,6500,.029,1.4)
    elif name=="crowd":
        # Diffuse swells and independent hand claps. No words or voice models.
        f.air(0,1.36,1.09,240,925,.225,1.35)
        f.air(.07,1.07,.24,720,2500,.29,1.65)
        for _ in range(94):
            t=f.rng.uniform(.04,1.18)
            f.air(t,.067,.19,770,4200,.001,5)
            f.air(t+.004,.055,.13,1120,5400,.0006,6)
    elif name=="scooter":
        f.rotor(0,1.53,.24,67,86,.16)
        f.air(.023,1.4,.41,120,1360,.53,1.1)
        f.bend(.31,1.24,.09,167,87,.45,.78,.076,.05)
    elif name=="quito_air":
        f.air(0,2.66,1.7,100,1100,.57,1.3,1.7)
        f.air(.09,2.57,.47,1900,5100,.52,1.2,4.3)
        for t in [.37,1.31,1.79]:
            f.air(t,.39,.28,2100,6050,.1,1.84,39)
            f.bend(t,.116,.05,3180,2420,.029,2.11,.073,.11)
    else:
        f.air(0,2.65,2.14,45,418,.52,1.19)
        f.air(.02,2.48,.58,241,1852,.49,1.27,2.6)
        for _ in range(120):
            t=f.rng.uniform(.04,2.5)
            f.air(t,.032,.11,3340,7900,.003,3)
    return f


# The actuator, material and envelope identify each of the regional machines.
# These are nonmusical mechanical transients. No speech or borrowed recordings.
def south_book():
    kits = json.loads((PATH.parents[2]/"data/league.json").read_text())["kits"][4:]
    return {row[12]: (kit, slot, row, kit["mod"][key])
            for kit in kits for slot,(key,row) in enumerate(kit["specials"].items())}


SOUTH = south_book()


def regional(name):
    kit,slot,m,prop = SOUTH[name]
    device = kit["machine"]
    span = .85 if slot == 4 else .245+m[1]*.009+m[2]*.003
    f = Field(name,span)
    pitch = kit["tone"]/100
    speed = (.88,1.15,.76,1.39,1.01)[slot]
    root = 189*pitch*speed
    snap = .022 if slot in (1,3) else .006
    if device == "clarin":
        f.air(.003,span*.66,.71,1120,4800,.018,3,19)
        for gain in [1.0,2.13,4.69]:
            f.bend(snap,span*.7,.49/gain,root*gain*.47,root*gain*1.6,.021,2.7,.12,.042)
    elif device in ("brote","termo"):
        # Splitting branch and dry leaves vs a hollow wooden cup and silver lip.
        f.bend(.004,.178,.61,root*1.82,root*.48,.001,5,.02,.07)
        count = 16 if device == "brote" else 6
        for _ in range(count):
            f.air(f.rng.random()*span*.52,.067,.54,770,7330,.001,5.4)
        if device=="termo":
            f.latch(snap,root*4.5,.45,.22)
            f.air(.064,.24,.63,200,1300,.019,3,44)
    elif device == "pliego":
        for i in range(5):
            f.air(.014*i,.083,.87-i*.122,930,6480,.0012,3.5)
        f.air(.057,span*.71,.89,940,4170,.031,5,52*speed)
    elif device == "forja":
        f.latch(.003,root*1.7,1.12,.298)
        f.rotor(.008,span*.59,.64,55,107*speed,.87)
        for _ in range(13):
            f.latch(.041+f.rng.random()*.18,f.rng.uniform(2000,3700),.13,.043)
    elif device == "sonar":
        for t in [0,.031,.094,.146]:
            f.bend(t,span*.31,.31,root*5.1,root*1.31,.002,3,.11,.076)
            f.air(t,.114,.31,949,5990,.013,2.7)
    elif device == "marea":
        f.air(0,span,.86,95,4900,.036,2.8,11.3*speed)
        for _ in range(16):
            f.bend(f.rng.uniform(.02,span*.63),.052,.17,root*.7,root*f.rng.uniform(2,8),.001,4,.009)
    elif device in ("egida","lumen"):
        for i in range(10):
            at = i**1.4*.0062
            f.latch(at,root*f.rng.uniform(2.14,7.28),.54-i*.02,.14)
        if device == "lumen":
            f.bend(.01,span*.61,.42,root*.45,root*6,.024,2.35,.36)
        else:
            f.air(.055,.19,1.26,500,6240,.001,5.3)
    elif device == "trueno":
        f.air(0,.066,1.72,650,8320,.001,5.6)
        f.air(.04,span*.93,1.33,39,440,.034,3.7,24*speed)
        for _ in range(4):
            f.thump(f.rng.uniform(.03,.19),.58)
    elif device == "galope":
        for t in [.007,.046,.131,.16]:
            f.latch(t,root*1.15,.6,.086)
            f.thump(t,.6,.13)
    elif device == "caldero":
        f.air(.011,span*.85,1.03,600,4430,.07,2,24)
        f.latch(.009,root*1.52,.65,.25)
        for _ in range(12):
            f.bend(f.rng.random()*span*.56,.069,.24,80,root*1.66,.003,2,.11)
    elif device == "muralla":
        f.thump(.003,1.2,.32)
        for i in range(9):
            f.air(f.rng.uniform(.012,.142),.12,.88,70,1930,.001,4.1)
            f.latch(.024+.017*i,root*f.rng.uniform(.91,1.75),.39,.09)
    elif device == "repique":
        f.latch(.004,root,.6,.16)
        for p in [1,2.76,4.07,6.38]:
            f.bend(.011,span*.96,.58/math.sqrt(p),root*1.06*p,root*p,.001,2.8,.012)
    elif device == "naipe":
        for i in range(10):
            f.latch(i*.01+i*i*.002,root*f.rng.uniform(2.4,4.7),.49,.05)
    elif device == "plano":
        f.bend(.008,.16,.33,root*4,root,.003,4,.19,.32)
        f.air(.038,.259,.87,2310,8060,.05,3,88)
        f.latch(.106,root,.9,.114)
    elif device == "octava":
        f.rotor(.008,span*.66,.45,47,93*speed,.45)
        f.bend(.022,span*.82,.34,317,69*speed,.031,2.6,.26,.1)
        f.air(.004,span*.42,1.1,400,2900,.003,3.1,45)
    elif device == "orbita":
        for ratio in [.92,1.14,1.7]:
            f.bend(0,span*.86,.22,root*ratio*4,root*ratio*.24,.022,2.4,.37,.021)
        f.air(.041,span*.78,.71,110,2300,.071,3.9,22*speed)
    elif device == "pulso":
        f.thump(.001,1,.19)
        f.thump(.103,.66,.16)
        f.bend(.005,.097,.26,root*3.7,root*3,.005,3)
        f.air(.11,span*.4,.66,1300,7590,.002,4)
    elif device == "antena":
        for i in range(5):
            f.air(i*.029,.061,.8,128,8730,.003,2)
        f.bend(.024,span*.7,.35,root*.29,root*6.16,.013,3,.84,.155)
    elif device == "expreso":
        f.rotor(.002,span*.86,.94,33,88*speed,.58)
        f.air(.075,span*.55,.71,1170,6900,.008,2,17)
        f.latch(.119,root*1.41,.66)
    else:
        raise ValueError(device)

    if prop.get("draw"):
        f.air(0,span*.59,.75,390,2900,span*.37,.6,28)
    if prop.get("shot") or slot==3:
        f.bend(.015,.235,.43,61,427*speed,.029,2.7,.07,.038)
    if prop.get("armor") or prop.get("reply"):
        f.latch(.065,root*2.15,.75)
    if m[11]=="low":
        f.air(.01,.224,1.3,90,1560,.024,3,67)
    for beat in prop.get("beats",[1]):
        f.thump((beat-1)/60 + snap,.68 if slot<4 else 1.11)
    if slot == 4:
        f.air(.09,.713,1.39,45,3340,.058,3.5,17.56)
        f.bend(.052,.75,.41,174*speed,39,.004,3.6,.12,.13)
        f.room(.21)
    else:
        f.room(.109)
    return f


GROUPS = [
    (regional, " ".join(SOUTH)),
    (stage,"dance slide reprise lift wave"),
    (chain,"saw rush vault rake storm"),
    (psychic,"orb pull reflect megaphone mind discharge"),
    (machine,"turbo spin shield hydro platform"),
    (plaza,"shutter wings crowd scooter quito_air mayo_air")
]


def build(check=False):
    names=set()
    total=0
    for generator,group in GROUPS:
        for name in group.split():
            assert name not in names
            names.add(name)
            pcm=generator(name).pcm()
            total+=len(pcm)
            file=PATH/(name+".wav")
            if check:
                with wave.open(str(file),"rb") as inp:
                    assert inp.getparams()[:4]==(1,2,RATE,len(pcm)//2),name
                    data=inp.readframes(inp.getnframes())
                    if data!=pcm:
                        # Different libm implementations can round either way
                        # at a quantization boundary. Never ignore an audible change.
                        expected=array.array("h",pcm)
                        actual=array.array("h",data)
                        if sys.byteorder!="little":
                            expected.byteswap()
                            actual.byteswap()
                        if max(abs(a-b) for a,b in zip(expected,actual))>1:
                            raise ValueError("Changed sample in "+name)
            else:
                with wave.open(str(file),"wb") as out:
                    out.setparams((1,2,RATE,0,"NONE","not compressed"))
                    out.writeframes(pcm)
    print(len(names),"PCM16 cues",total,"bytes","verified" if check else "written")


if __name__=="__main__":
    build("--check" in sys.argv)
