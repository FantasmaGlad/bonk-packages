#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
"""Usage: test-fdroid.py <site directory> <certificate>

Reads the signed F-Droid repository of the site as a client does, with the fingerprint of the certificate, then
checks that another key and an altered index or APK are refused.
"""
import functools
import hashlib
import http.server
import shutil
import ssl
import sys
import tempfile
import threading
import urllib.request
from collections.abc import Callable
from pathlib import Path

from fdroidserver import common, index

APP = "app.bonkos.bonk"
REPO = Path("fdroid/repo")


class Quiet(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *_: object) -> None:
        pass


def versions(site: Path, fingerprint: str) -> list[str]:
    """The versions that a client is offered, each APK compared with the signed index."""
    with http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(Quiet, directory=site)) as server:
        threading.Thread(target=server.serve_forever, daemon=True).start()
        address = f"http://127.0.0.1:{server.server_port}/{REPO}"
        try:
            data, _ = index.download_repo_index_v2(f"{address}?fingerprint={fingerprint}")
            found = []
            for version in data["packages"][APP]["versions"].values():
                with urllib.request.urlopen(address + version["file"]["name"]) as answer:
                    if hashlib.sha256(answer.read()).hexdigest() != version["file"]["sha256"]:
                        raise ValueError(f"{version['file']['name']}: not the file of the index")
                manifest = version["manifest"]
                found.append(f"{manifest['versionName']} {' '.join(manifest['nativecode'])}")
            return sorted(found)
        finally:
            server.shutdown()


def flip(path: Path) -> None:
    content = bytearray(path.read_bytes())
    content[len(content) // 2] ^= 1
    path.write_bytes(content)


def lengthened_index(repo: Path) -> None:
    (repo / "index-v2.json").write_text((repo / "index-v2.json").read_text(encoding="utf-8") + "\n", encoding="utf-8")


def refused(site: Path, fingerprint: str, alter: Callable[[Path], None]) -> bool:
    with tempfile.TemporaryDirectory() as folder:
        shutil.copytree(site / REPO, Path(folder) / REPO)
        alter(Path(folder) / REPO)
        try:
            versions(Path(folder), fingerprint)
        except Exception as error:
            print(f"OK refused: {type(error).__name__}")
            return True
    return False


def main() -> int:
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    site = Path(sys.argv[1])
    certificate = ssl.PEM_cert_to_DER_cert(Path(sys.argv[2]).read_text(encoding="ascii"))
    fingerprint = hashlib.sha256(certificate).hexdigest()
    common.config = {"jarsigner": shutil.which("jarsigner")}
    offered = versions(site, fingerprint)
    print(f"OK {', '.join(offered)}")
    index.get_index_from_jar(str(site / REPO / "index-v1.jar"), fingerprint, allow_deprecated=True)
    print("OK index-v1.jar")
    cases: dict[str, tuple[str, Callable[[Path], None]]] = {
        "another key": (hashlib.sha256(b"another key").hexdigest(), lambda _: None),
        "an altered index": (fingerprint, lengthened_index),
        "an altered signature": (fingerprint, lambda repo: flip(repo / "entry.jar")),
        "an altered APK": (fingerprint, lambda repo: flip(sorted(repo.glob("*.apk"))[0])),
    }
    accepted = [name for name, (key, alter) in cases.items() if not refused(site, key, alter)]
    if accepted:
        print(f"ERROR: accepted: {', '.join(accepted)}", file=sys.stderr)
    return 1 if accepted else 0


if __name__ == "__main__":
    sys.exit(main())
