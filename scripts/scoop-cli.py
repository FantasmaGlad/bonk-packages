#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
"""Usage: scoop-cli.py <SHA256SUMS> <version>"""
import json
import re
import sys
from pathlib import Path

path, version = Path(sys.argv[1]), sys.argv[2]
hashes = {}
for line in path.read_text(encoding="utf-8").splitlines():
    m = re.fullmatch(r"([0-9a-f]{64}) [ *](\S+)", line.strip())
    if m:
        hashes[m.group(2)] = m.group(1)


def entry(target: str) -> dict[str, str]:
    folder = f"bonk-cli-{version}-{target}"
    return {
        "url": f"https://packages.bonk-os.app/dl/scoop/v{version}/{folder}.zip",
        "hash": hashes[f"{folder}.zip"],
        "extract_dir": folder,
    }


print(
    json.dumps(
        {
            "version": version,
            "description": "Writes bootable images to USB drives, command line only.",
            "homepage": "https://bonk-os.app",
            "license": "MIT",
            "architecture": {
                "64bit": entry("windows-x86_64"),
                "arm64": entry("windows-aarch64"),
                "32bit": entry("windows-i686"),
            },
            "bin": "bonk.exe",
            "checkver": {"github": "https://github.com/FantasmaGlad/Bonk"},
        },
        indent=2,
    )
)
