#!/usr/bin/env python3
"""Usage: counters.py <ledger directory> [YYYY-MM-DD ...]

Counts the downloads of each channel on packages.bonk-os.app for each given UTC day (by default the days of
the last 30 not yet counted), from Cloudflare's request analytics, reads the downloads of Bonk's program files
on GitHub, then rewrites downloads.json and the badges. Needs CLOUDFLARE_ANALYTICS_TOKEN,
CLOUDFLARE_ZONE_ID and BONK_REPOSITORY (owner/name); GITHUB_TOKEN when set.
"""
import datetime
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

HOST = "packages.bonk-os.app"
GRAPHQL = "https://api.cloudflare.com/client/v4/graphql"
RELEASES = "https://api.github.com/repos/{}/releases?per_page=100&page={}"
LIMIT = 10000
# Program files only: hash lists, signatures, keys and manifests are fetched along an install.
PROGRAM_TYPES = {
    "archive": r"bonk(-cli)?-[^/]+\.(tar\.gz|zip)",
    "installer": r"bonk-[^/]+\.(exe|dmg)",
    "package": r"bonk(-cli)?[-_][^/]+\.(deb|rpm|pkg\.tar\.zst|pkg)",
    "android": r"bonk-[^/]+\.apk",
}
TYPES = {kind: re.compile(rf"^{pattern}$") for kind, pattern in PROGRAM_TYPES.items()}
PROGRAM = "(?:" + "|".join(PROGRAM_TYPES.values()) + ")"
SCHEMA_VERSION = 1
# Cloudflare's request analytics are sampled then extrapolated: these fields are estimates, the others exact.
SAMPLED = ["total", "raw", "repositories", "channels"]
ATTEMPTS = 3
RETRY_WAIT = 20
# Cloudflare keeps 31 days of request analytics.
KEPT_DAYS = 30
# A channel is counted on a 302 of /dl/<channel>/, the README links on their /download/ page,
# a repository on the packages it serves itself.
CHANNELS = {
    "homebrew": (302, re.compile(r"^/dl/homebrew/v[^/]+/bonk(-cli)?-[^/]+\.tar\.gz$")),
    "script": (302, re.compile(r"^/dl/script/v[^/]+/bonk-cli-[^/]+\.(tar\.gz|zip)$")),
    "scoop": (302, re.compile(r"^/dl/scoop/v[^/]+/bonk(-cli)?-[^/]+\.zip$")),
    "gentoo": (302, re.compile(r"^/dl/gentoo/v[^/]+/bonk(-cli)?_[^/]+\.deb$")),
    "site": (302, re.compile(rf"^/dl/site/v[^/]+/{PROGRAM}$")),
    "readme": (200, re.compile(rf"^/download/{PROGRAM}/(index\.html)?$")),
    "apt": (200, re.compile(r"^/debian/pool/[^/]+\.deb$")),
    "rpm": (200, re.compile(r"^/rpm/[^/]+/[^/]+\.rpm$")),
    "pacman": (200, re.compile(r"^/arch/[^/]+/[^/]+\.pkg\.tar\.zst$")),
    "termux": (200, re.compile(r"^/termux/pool/[^/]+\.deb$")),
    "freebsd": (200, re.compile(r"^/freebsd/[^/]+/bonk[^/]*\.pkg$")),
}
# Served by the repositories themselves; the redirected channels reach GitHub and are in its count.
REPOSITORIES = ["apt", "rpm", "pacman", "termux", "freebsd"]
QUERY = """query($zone: String!, $day: Date!) { viewer { zones(filter: {zoneTag: $zone}) {
  httpRequestsAdaptiveGroups(limit: %d, filter: {date: $day, clientRequestHTTPHost: "%s"}) {
    count dimensions { clientRequestPath edgeResponseStatus } } } } }""" % (LIMIT, HOST)


def fetch_json(request: urllib.request.Request):
    with urllib.request.urlopen(request, timeout=60) as response:
        return json.load(response)


def read_json(request: urllib.request.Request, wait: float = RETRY_WAIT):
    """A network or server failure is retried; a client error (4xx) is final."""
    for attempt in range(1, ATTEMPTS):
        try:
            return fetch_json(request)
        except urllib.error.HTTPError as error:
            if error.code < 500:
                raise
        except (urllib.error.URLError, TimeoutError, ConnectionError):
            pass
        print(f"retry {attempt}/{ATTEMPTS - 1}: {request.full_url}", file=sys.stderr)
        time.sleep(wait)
    return fetch_json(request)


def channel(path: str, status: int) -> str | None:
    for name, (expected, pattern) in CHANNELS.items():
        if status == expected and pattern.match(path):
            return name
    return None


def count(groups: list[dict]) -> dict[str, int]:
    counts = dict.fromkeys(CHANNELS, 0)
    for group in groups:
        dimensions = group["dimensions"]
        name = channel(dimensions["clientRequestPath"], dimensions["edgeResponseStatus"])
        if name:
            counts[name] += group["count"]
    return counts


def query(day: str) -> list[dict]:
    body = json.dumps({"query": QUERY, "variables": {"zone": os.environ["CLOUDFLARE_ZONE_ID"], "day": day}})
    request = urllib.request.Request(GRAPHQL, data=body.encode(), headers={
        "Authorization": "Bearer " + os.environ["CLOUDFLARE_ANALYTICS_TOKEN"], "Content-Type": "application/json"})
    data = read_json(request)
    if data.get("errors"):
        raise SystemExit(f"ERROR Cloudflare {day}: {data['errors']}")
    groups = data["data"]["viewer"]["zones"][0]["httpRequestsAdaptiveGroups"]
    if len(groups) >= LIMIT:
        raise SystemExit(f"ERROR Cloudflare {day}: {LIMIT} groups, truncated count")
    return groups


def github_type(name: str) -> str | None:
    return next((kind for kind, pattern in TYPES.items() if pattern.match(name)), None)


# Program files carry their version in their name; SHA256SUMS and the manifests repeat in every release.
def github_key(tag: str, name: str) -> str:
    return name if github_type(name) else f"{tag}/{name}"


def read_github() -> dict[str, int]:
    headers = {"Accept": "application/vnd.github+json", "User-Agent": "bonk-packages"}
    if os.environ.get("GITHUB_TOKEN"):
        headers["Authorization"] = "Bearer " + os.environ["GITHUB_TOKEN"]
    files: dict[str, int] = {}
    for page in range(1, 100):
        request = urllib.request.Request(RELEASES.format(os.environ["BONK_REPOSITORY"], page), headers=headers)
        releases = read_json(request)
        for release in releases:
            for asset in release["assets"]:
                files[github_key(release["tag_name"], asset["name"])] = asset["download_count"]
        if len(releases) < 100:
            break
    return files


# A deleted release takes its counters with it on GitHub: the ledger keeps the highest count seen per file.
def keep_github(ledger: Path, read: dict[str, int]) -> dict[str, int]:
    path = ledger / "github.json"
    kept = json.loads(path.read_text()) if path.exists() else {}
    for name, number in read.items():
        kept[name] = max(kept.get(name, 0), number)
    path.write_text(json.dumps(dict(sorted(kept.items())), indent=1) + "\n")
    return kept


def compact(number: int) -> str:
    for threshold, suffix in ((1_000_000, "M"), (1_000, "k")):
        if number >= threshold:
            return f"{number / threshold:.1f}".rstrip("0").rstrip(".") + suffix
    return str(number)


def badge(ledger: Path, name: str, label: str, number: int) -> None:
    endpoint = {"schemaVersion": 1, "label": label, "message": compact(number), "color": "brightgreen"}
    (ledger / f"{name}.json").write_text(json.dumps(endpoint) + "\n")


def write_totals(ledger: Path, github: dict[str, int]) -> dict:
    channels = dict.fromkeys(CHANNELS, 0)
    days = sorted((ledger / "days").glob("*.json"))
    for day in days:
        for name, number in json.loads(day.read_text()).items():
            channels[name] = channels.get(name, 0) + number
    by_type = dict.fromkeys(TYPES, 0)
    for name, number in github.items():
        kind = github_type(name)
        if kind:
            by_type[kind] += number
    repositories = sum(channels[name] for name in REPOSITORIES)
    summary = {
        "schema_version": SCHEMA_VERSION,
        "sampled": SAMPLED,
        "counted_until": days[-1].stem if days else None,
        "total": sum(by_type.values()) + repositories,
        "raw": sum(github.values()) + repositories,
        # Every file of every release, as GitHub counts it, deleted releases included.
        "github": {"total": sum(by_type.values()), **by_type, "all_files": sum(github.values())},
        "repositories": repositories,
        "channels": channels,
    }
    (ledger / "downloads.json").write_text(json.dumps(summary, indent=1) + "\n")
    badge(ledger, "total", "Downloads", summary["total"])
    badge(ledger, "releases", "Downloads", summary["github"]["all_files"])
    badge(ledger, "homebrew", "Homebrew downloads", channels["homebrew"])
    badge(ledger, "packages", "Package downloads", repositories + channels["script"] + channels["scoop"] + channels["gentoo"])
    return summary


# Today is still being counted: only finished days, from the oldest Cloudflare keeps.
def days_to_count(ledger: Path, today: datetime.date) -> list[str]:
    days = [(today - datetime.timedelta(days=offset)).isoformat() for offset in range(KEPT_DAYS, 0, -1)]
    return [day for day in days if not (ledger / "days" / f"{day}.json").exists()]


def main() -> None:
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    ledger = Path(sys.argv[1])
    (ledger / "days").mkdir(parents=True, exist_ok=True)
    days = sys.argv[2:] or days_to_count(ledger, datetime.datetime.now(datetime.timezone.utc).date())
    for day in days:
        counts = count(query(day))
        (ledger / "days" / f"{day}.json").write_text(json.dumps(counts, indent=1) + "\n")
        print(day, counts)
    print(json.dumps(write_totals(ledger, keep_github(ledger, read_github()))))


if __name__ == "__main__":
    main()
