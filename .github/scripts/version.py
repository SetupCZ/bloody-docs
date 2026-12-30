"""Compare the compiler's package version to the pre-push or PR base manifest."""
import re
import subprocess
import sys


def stable(value):
    if not re.fullmatch(r"(?:0|[1-9]\d*)(?:\.(?:0|[1-9]\d*)){2}", value, re.ASCII):
        sys.exit(f"Expected a stable MAJOR.MINOR.PATCH version, got {value!r}")
    return tuple(map(int, value.split(".")))


base, version = sys.argv[1:]
manifest = subprocess.check_output(["git", "show", f"{base}:package.blood"], text=True)
previous = re.search(r'^\s*version:\s*"([^"]+)"', manifest, re.MULTILINE)
if not previous:
    sys.exit("Cannot identify the previous version in package.blood")
if stable(version) < stable(previous[1]):
    sys.exit(f"Version must not decrease: {previous[1]} -> {version}")
print(f"version={version}")
print(f"changed={str(version != previous[1]).lower()}")
