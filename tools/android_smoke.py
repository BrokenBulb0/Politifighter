"""Exercise Android system input and the native activity in an isolated x86_64 AVD."""
from pathlib import Path
import struct
import subprocess
import time

OUT = Path("builds/device")
PACKAGE = "io.github.brokenbulb0.politifighter"


def adb(*args):
    return subprocess.check_output(["adb", *args], timeout=35)


def logs():
    return adb("logcat", "-d", "-v", "brief").decode(errors="replace")


def expect(tag, timeout=35):
    end = time.monotonic() + timeout
    while time.monotonic() < end:
        log = logs()
        for line in reversed(log.splitlines()):
            if "PF_DEVICE "+tag in line:
                print(line.strip(),flush=True)
                return
        if any(s in log for s in ["SCRIPT ERROR", "FATAL EXCEPTION: main"]):
            break
        time.sleep(0.5)
    raise RuntimeError("Android did not reach "+tag)


def capture(name):
    # Surface creation can precede shader compilation on a cold device.
    for attempt in range(15):
        raw = adb("exec-out","screencap","-p")
        if raw.startswith(b"\x89PNG") and len(raw)>=15000:
            break
        time.sleep(0.5)
    else:
        raise RuntimeError(f"Invalid screenshot of {name} ({len(raw)} bytes)")
    w,h = struct.unpack(">II",raw[16:24])
    if w <= h:
        raise RuntimeError("Expected a landscape frame")
    (OUT / ("android-"+name+".png")).write_bytes(raw)
    return w,h


def main():
    adb("logcat","-c")
    adb("shell","monkey","-p",PACKAGE,"-c","android.intent.category.LAUNCHER","1")
    expect("home.",75)
    time.sleep(1)
    w,h = capture("home")
    print("Android",w,h)
    scale = min(w/640,h/360)

    def point(x,y):
        return str(round(w/2+(x-320)*scale)),str(round(h/2+(y-180)*scale))

    for x,y,target in [(493,202,"select.0."),(300,100,"select.1."),(490,100,"stage.1."),
                       (130,140,"fight.1.fight.0 training")]:
        adb("shell","input","tap",*point(x,y))
        expect(target)
    capture("fight")
    # A short stationary swipe keeps the touch held long enough for a rendered frame.
    pad_x = 531+max(0,min(80,int((w/scale-640)/2)))
    pos=point(pad_x,252)
    adb("shell","input","swipe",*pos,*pos,"420")
    expect("fight.1.fight.64 training")
    adb("shell","input","tap",*point(320,69))
    expect("pause.1.fight")
    time.sleep(0.5)
    capture("pause")
    # A transition label cannot stand in for a resumed physics frame.
    original=logs()
    adb("logcat","-c")
    adb("shell","input","tap",*point(308,118))
    expect("fight.1.fight.0 training")
    if "fight.1.fight.0 training" not in logs().rsplit("PF_DEVICE ",1)[-1]:
        raise RuntimeError("Input remained held or the fight did not resume")
    before=original+"\n"+logs()
    if any(marker in before for marker in ["SCRIPT ERROR","CanvasShaderGLES3: Program linking failed"]):
        raise RuntimeError("Android script or shader diagnostics")
    (OUT/"before-interrupt.log").write_text("\n".join(line for line in before.splitlines() if "godot" in line.lower()))
    # Clear old pause markers so the check cannot pass on a previous screen.
    adb("logcat","-c")
    adb("shell","input","keyevent","KEYCODE_HOME")
    # OnPause alone can still be mid-transition. Wait for this Godot surface
    # to leave the screen before handing the activity back to the launcher.
    for _ in range(40):
        lifecycle=[line for line in logs().splitlines() if "GodotFragment" in line]
        if all(any(state in line for line in lifecycle) for state in ("OnPause:","OnStop:")):
            break
        time.sleep(.5)
    else:
        raise RuntimeError("The Godot activity did not fully enter the background")
    # Surface teardown can finish asynchronously after the callback.
    time.sleep(1.5)
    activity=adb("shell","cmd","package","resolve-activity","--brief","-a","android.intent.action.MAIN",
                 "-c","android.intent.category.LAUNCHER",PACKAGE).decode().strip().splitlines()[-1]
    if not activity.startswith(PACKAGE+"/"):
        raise RuntimeError("Cannot resolve "+PACKAGE)
    print(adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER",
              "-f","0x10200000","-n",activity).decode())
    expect("pause.1.fight training",45)
    time.sleep(1.0)
    capture("restored")
    if "pause.1.fight training" not in logs().rsplit("PF_DEVICE ",1)[-1]:
        raise RuntimeError("Expected automatic pause after return")
    adb("shell","input","tap",*point(308,118))
    expect("fight.1.fight.0 training")
    adb("shell","input","swipe",*pos,*pos,"420")
    expect("fight.1.fight.64 training")
    for _ in range(20):
        if "fight.1.fight.0 training" in logs().rsplit("PF_DEVICE ",1)[-1]:
            break
        time.sleep(.25)
    else:
        raise RuntimeError("Attack remained pressed after background restoration")
    if any(marker in logs() for marker in ["SCRIPT ERROR","CanvasShaderGLES3: Program linking failed"]):
        raise RuntimeError("Android script or shader diagnostics")
    print("Android activity, tap, hold, release, pause, resume and interruption OK")


if __name__=="__main__":
    OUT.mkdir(exist_ok=True,parents=True)
    try:
        main()
    finally:
        relevant = [line for line in logs().splitlines() if "godot" in line.lower()
                    or "PF_DEVICE" in line or "AndroidRuntime" in line]
        (OUT/"android.log").write_text("\n".join(relevant)+"\n")
        print("\n".join(relevant[-20:]))
