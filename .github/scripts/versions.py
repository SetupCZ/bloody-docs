"""Keep each released handbook available even when main advances."""
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile
import zipfile


site = Path("docs/site")
archive = "bloody-docs-handbook.zip"
versions = site / "versions"
versions.mkdir()


def stage(tag, path):
    with zipfile.ZipFile(path) as book:
        info = json.loads(book.read("bloody-docs.docs.json"))["package"]
        if "v" + info["version"] != tag or "index.html" not in book.namelist():
            raise ValueError(f"Invalid handbook for {tag}")
        folder = versions / tag
        folder.mkdir()
        for name in book.namelist():
            if Path(name).name != name or name.startswith("."):
                raise ValueError(f"Unexpected handbook path: {name}")
            (folder / name).write_bytes(book.read(name))
        (folder / archive).write_bytes(path.read_bytes())


tags = subprocess.check_output([
    "gh", "api", "--paginate", "repos/{owner}/{repo}/releases?per_page=100",
    "--jq", f'.[] | select(.draft == false and .prerelease == false and '
            f'any(.assets[]; .name == "{archive}")) | .tag_name',
], text=True).splitlines()
new = os.environ.get("NEW_VERSION")
for tag in tags:
    if not re.fullmatch(r"v[0-9]+\.[0-9]+\.[0-9]+", tag):
        continue
    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run(["gh", "release", "download", tag, "-p", archive, "-p", "SHA256SUMS",
                        "--dir", tmp], check=True)
        path = Path(tmp) / archive
        digest = hashlib.sha256(path.read_bytes()).hexdigest()
        if f"{digest}  {archive}" not in (Path(tmp) / "SHA256SUMS").read_text().splitlines():
            raise ValueError(f"Invalid checksum for {tag}")
        stage(tag, path)
if new and f"v{new}" not in tags:
    stage(f"v{new}", site / archive)

links = [f'<li><a href="{p.name}/">{p.name}</a></li>' for p in sorted(
    versions.iterdir(), key=lambda p: tuple(map(int, p.name[1:].split("."))), reverse=True)]
(versions / "index.html").write_text(
    '<!doctype html><meta charset="utf-8"><title>Bloody Docs versions</title>'
    '<h1>Bloody Docs versions</h1><a href="../">Current handbook</a><ul>' + "".join(links) + "</ul>\n")
