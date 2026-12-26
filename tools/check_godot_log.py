"""Fail on script and engine diagnostics even when Godot exited zero."""
from pathlib import Path
import re
import sys

COLOR = re.compile(r"\x1b\[[0-9;]*m")


def problems(log):
    lines = COLOR.sub("", log).splitlines()
    for i, line in enumerate(lines):
        if line.strip() == 'ERROR: Condition "ret != noErr" is true. Returning: ""':
            if i+1 < len(lines) and 'at: get_system_ca_certificates (platform/macos/os_macos.mm:' in lines[i+1]:
                print("Host warning: macOS keychain unavailable in headless session. Network operations untested.",file=sys.stderr)
                continue
        if re.search(r'SCRIPT ERROR|ERROR:|Parse Error|Compilation failed', line):
            yield line


if __name__ == "__main__":
    log = Path(sys.argv[1])
    failures = list(problems(log.read_text(errors="replace")))
    if failures:
        raise SystemExit(f"{log} has {len(failures)} engine errors: {failures[0]}")
