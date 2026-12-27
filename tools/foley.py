"""Original non-musical arcade effects. Deterministic mono PCM at 22.05 kHz.

No speech, musical samples, tracks or recordings. The unit impulse generators
model friction, resonant materials, motor teeth and short air transients.
"""
import array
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


GROUPS = [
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
