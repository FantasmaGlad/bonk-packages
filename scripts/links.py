#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
"""Usage: links.py <tag vX.Y.Z> <site directory>

Writes download/<name without version>/index.html for each asset of the release: a stable address that
forwards to the latest file, so links in READMEs and pages never name a version.
"""
import html
import json
import re
import subprocess
import sys
from pathlib import Path

REPO = "FantasmaGlad/Bonk"


def stable(name: str, version: str) -> str:
    """bonk-0.1.0-linux-x86_64.tar.gz, bonk_0.1.0-1_amd64.deb: the name with its version and release removed."""
    return re.sub(rf"[-_]{re.escape(version)}(-1)?", "", name)


def page(target: str) -> str:
    url = html.escape(target, quote=True)
    return (
        '<!doctype html>\n<meta charset="utf-8">\n<title>Bonk</title>\n'
        f'<meta http-equiv="refresh" content="0; url={url}">\n'
        f'<link rel="canonical" href="{url}">\n<a href="{url}">{url}</a>\n'
    )


def main() -> None:
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    tag, site = sys.argv[1], Path(sys.argv[2])
    version = tag.removeprefix("v")
    output = subprocess.run(
        ["gh", "release", "view", tag, "--repo", REPO, "--json", "assets"],
        check=True, capture_output=True, text=True,
    ).stdout
    names = [asset["name"] for asset in json.loads(output)["assets"]]
    seen: dict[str, str] = {}
    for name in names:
        key = stable(name, version)
        if key in seen:
            raise SystemExit(f"two files for {key}: {seen[key]}, {name}")
        seen[key] = name
        folder = site / "download" / key
        folder.mkdir(parents=True, exist_ok=True)
        target = f"https://github.com/{REPO}/releases/download/{tag}/{name}"
        (folder / "index.html").write_text(page(target), encoding="utf-8")
    print(f"{len(seen)} stable links to {tag}")


if __name__ == "__main__":
    main()
