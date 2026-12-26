"""Produce a debug-only Android App Bundle from the project's signed Godot APK.

Use this on an offline build machine. For release, use the Gradle export preset,
your own upload key and the Android SDK level required by the intended store.
"""
from pathlib import Path
import argparse
import os
import re
import shutil
import subprocess
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]
ANDROID = ROOT / "builds/native/android"


def run(*command):
    subprocess.run([str(v) for v in command],check=True)


def module_path(path):
    if path == "AndroidManifest.xml":
        return "manifest/AndroidManifest.xml"
    if path.startswith("META-INF/") or path.endswith("/"):
        return None
    if re.fullmatch(r"classes\d*\.dex",path):
        return "dex/"+path
    if path == "resources.pb" or path.startswith(("assets/","res/","lib/")):
        return path
    return "root/"+path


def build(template,bundletool,apk):
    if not template.is_file() or not bundletool.is_file():
        raise FileNotFoundError("Supply android_debug.apk from Godot and bundletool-all.jar")
    run("apksigner","verify",apk)
    with tempfile.TemporaryDirectory(prefix="pf-aab-") as d:
        folder = Path(d)
        # Godot strips an unused alternate icon XML yet keeps its reference in
        # the resource table. AAPT2 resolves every path, including that one.
        staging = folder / "staging.zip"
        themed = "res/mipmap-anydpi-v26/themed_icon.xml"
        with zipfile.ZipFile(apk) as src, zipfile.ZipFile(staging,"w") as dst:
            for item in src.infolist():
                if not item.filename.startswith("META-INF/"):
                    dst.writestr(item.filename,src.read(item))
            if themed not in src.namelist():
                with zipfile.ZipFile(template) as base:
                    dst.writestr(themed,base.read(themed))
        proto = folder / "proto.apk"
        run("aapt2","convert","--output-format","proto","-o",proto,staging)
        module = folder / "base.zip"
        with zipfile.ZipFile(proto) as src,zipfile.ZipFile(module,"w") as dst:
            for path in sorted(src.namelist()):
                target=module_path(path)
                if target:
                    dst.writestr(target,src.read(path))
        result = folder / "Politifighter-debug-unsigned.aab"
        tool=["java","-jar",bundletool]
        run(*tool,"build-bundle","--modules="+str(module),"--output="+str(result))
        run(*tool,"validate","--bundle="+str(result))
        with zipfile.ZipFile(result) as check:
            names=check.namelist()
            assert "base/assets/project.binary" in names
            for arch in ["armeabi-v7a","arm64-v8a"]:
                assert "base/lib/"+arch+"/libgodot_android.so" in names
            for code in ["ecu-1","ecu-2","ecu-3","arg-1"]:
                assert "base/assets/assets/fighters/"+code+"/portrait.png.import" in names
        out = ANDROID/result.name
        shutil.copyfile(result,out)
        print(out,out.stat().st_size)


if __name__ == "__main__":
    cli=argparse.ArgumentParser()
    cli.add_argument("--template",type=Path,required=True)
    cli.add_argument("--bundletool",type=Path,required=True)
    cli.add_argument("--apk",type=Path,default=ANDROID/"Politifighter.apk")
    arguments=cli.parse_args()
    build(arguments.template,arguments.bundletool,arguments.apk)
