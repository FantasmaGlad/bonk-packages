#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
"""Usage: appstream.py <extracted packages> <catalog directory> <site directory>

Reads one <architecture>/<package>/ tree per package and writes the AppStream catalog of their applications:
<architecture>.xml, icons-<size>.tar for each icon size, and icons.tar with one folder per size. The icons that
the catalog names by address go to media/ in the site.
Without a metainfo file in the packages, writes nothing.
"""
import gzip
import subprocess
import sys
import tarfile
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path

ORIGIN = "bonk"
MEDIA = "media"
MEDIA_URL = f"https://packages.bonk-os.app/{MEDIA}"


def metainfo_files(package: Path) -> list[Path]:
    return sorted((package / "usr/share/metainfo").glob("*.xml"))


def appstreamcli(command: str, *arguments: str, subject: Path) -> None:
    if subprocess.run(["appstreamcli", command, "--no-net", *arguments, str(subject)]).returncode != 0:
        raise SystemExit(f"ERROR: appstreamcli {command} refuses {subject}; nothing is published")


def compose(package: Path, icons: Path, media: Path) -> list[ET.Element]:
    with tempfile.TemporaryDirectory() as data:
        appstreamcli(
            "compose", "--no-color", "--print-report=full", f"--origin={ORIGIN}", f"--data-dir={data}",
            f"--icons-dir={icons}", f"--media-dir={media}", f"--media-baseurl={MEDIA_URL}", "--no-partial-urls",
            subject=package,
        )
        with gzip.open(Path(data, f"{ORIGIN}.xml.gz")) as catalog:
            components = ET.parse(catalog).getroot().findall("component")
    if not components:
        raise SystemExit(f"ERROR: the metadata of {package} describes no application; nothing is published")
    for component in components:
        ET.SubElement(component, "pkgname").text = package.name
    return components


def write_catalog(packages: list[Path], icons: Path, media: Path, target: Path) -> None:
    root = ET.Element("components", version="1.0", origin=ORIGIN)
    for package in packages:
        root.extend(compose(package, icons, media))
    ids = [component.findtext("id") for component in root]
    if len(ids) != len(set(ids)):
        raise SystemExit(f"ERROR: {target.stem} describes an application twice; nothing is published")
    ET.indent(root)
    ET.ElementTree(root).write(target, encoding="utf-8", xml_declaration=True)
    appstreamcli("validate", subject=target)


def write_tar(target: Path, folder: Path, date: int) -> None:
    def fixed(entry: tarfile.TarInfo) -> tarfile.TarInfo:
        entry.uid = entry.gid = 0
        entry.uname = entry.gname = ""
        entry.mode = 0o755 if entry.isdir() else 0o644
        entry.mtime = date
        return entry

    with tarfile.open(target, "w", format=tarfile.USTAR_FORMAT) as archive:
        for path in sorted(folder.iterdir()):
            archive.add(path, path.name, filter=fixed)


def main() -> None:
    if len(sys.argv) != 4:
        raise SystemExit(__doc__)
    trees, catalog, site = map(Path, sys.argv[1:])
    described = [package for package in sorted(trees.glob("*/*")) if metainfo_files(package)]
    if not described:
        return
    date = max(int(path.stat().st_mtime) for package in described for path in metainfo_files(package))
    catalog.mkdir(parents=True)
    with tempfile.TemporaryDirectory() as folder:
        icons = Path(folder)
        for arch in sorted({package.parent for package in described}):
            packages = [package for package in described if package.parent == arch]
            write_catalog(packages, icons, site / MEDIA, catalog / f"{arch.name}.xml")
        write_tar(catalog / "icons.tar", icons, date)
        for size in sorted(icons.iterdir()):
            write_tar(catalog / f"icons-{size.name}.tar", size, date)


if __name__ == "__main__":
    main()
