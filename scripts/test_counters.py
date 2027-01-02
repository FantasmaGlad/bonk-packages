# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
import datetime
import json
import tempfile
import unittest
import urllib.error
from unittest import mock
from pathlib import Path

import counters


def group(path: str, status: int, number: int) -> dict:
    return {"count": number, "dimensions": {"clientRequestPath": path, "edgeResponseStatus": status}}


class Channels(unittest.TestCase):
    def test_each_path_goes_to_its_channel(self):
        cases = [
            ("/dl/homebrew/v0.1.6/bonk-0.1.6-macos-aarch64.tar.gz", 302, "homebrew"),
            ("/dl/homebrew/v0.1.6/bonk-cli-0.1.6-linux-x86_64.tar.gz", 302, "homebrew"),
            ("/dl/script/v0.1.6/bonk-cli-0.1.6-windows-x86_64.zip", 302, "script"),
            ("/dl/script/v0.1.6/SHA256SUMS", 302, None),
            ("/dl/scoop/v0.1.6/bonk-0.1.6-windows-x86_64.zip", 302, "scoop"),
            ("/dl/gentoo/v0.1.12/bonk_0.1.12-1_amd64.deb", 302, "gentoo"),
            ("/dl/gentoo/v0.1.12/bonk-cli_0.1.12-1_riscv64.deb", 302, "gentoo"),
            ("/dl/gentoo/v0.1.12/bonk-0.1.12-linux-x86_64.tar.gz", 302, None),
            ("/debian/pool/bonk_0.1.6-1_amd64.deb", 200, "apt"),
            ("/debian/pool/bonk_0.1.6-1_amd64.deb", 304, None),
            ("/debian/dists/stable/InRelease", 200, None),
            ("/rpm/x86_64/bonk-0.1.6-1.x86_64.rpm", 200, "rpm"),
            ("/arch/x86_64/bonk-0.1.6-1-x86_64.pkg.tar.zst", 200, "pacman"),
            ("/arch/aarch64/bonk-cli-0.1.6-1-aarch64.pkg.tar.zst", 200, "pacman"),
            ("/arch/x86_64/bonk-0.1.6-1-x86_64.pkg.tar.zst.sig", 200, None),
            ("/termux/pool/bonk_0.1.6_aarch64.deb", 200, "termux"),
            ("/freebsd/amd64/bonk-0.1.14-freebsd-x86_64.pkg", 200, "freebsd"),
            ("/freebsd/riscv64/bonk-cli-0.1.14-freebsd-riscv64.pkg", 200, "freebsd"),
            ("/freebsd/amd64/packagesite.pkg", 200, None),
            ("/freebsd/amd64/data.pkg", 200, None),
            ("/freebsd/amd64/meta.conf", 200, None),
            ("/download/bonk-freebsd-x86_64.pkg/", 200, "readme"),
            ("/dl/site/v0.1.6/bonk-0.1.6-windows-x86_64-setup.exe", 302, "site"),
            ("/dl/site/v0.1.6/bonk_0.1.6-1_amd64.deb", 302, "site"),
            ("/download/bonk-linux-x86_64.tar.gz/", 200, "readme"),
            ("/download/bonk-cli-windows-x86_64.zip/index.html", 200, "readme"),
            ("/download/SHA256SUMS/", 200, None),
            ("/dl/homebrew/v0.1.6/bonk-0.1.6-macos-aarch64.tar.gz", 404, None),
        ]
        for path, status, expected in cases:
            with self.subTest(path=path, status=status):
                self.assertEqual(counters.channel(path, status), expected)

    def test_groups_add_up_per_channel(self):
        counts = counters.count([
            group("/debian/pool/bonk_0.1.6-1_amd64.deb", 200, 3),
            group("/debian/pool/bonk-cli_0.1.6-1_arm64.deb", 200, 2),
            group("/index.html", 200, 40),
        ])
        self.assertEqual(counts["apt"], 5)
        self.assertEqual(sum(counts.values()), 5)


class Github(unittest.TestCase):
    def test_only_program_files_count(self):
        cases = [
            ("bonk-0.1.6-linux-x86_64.tar.gz", "archive"),
            ("bonk-cli-0.1.6-windows-x86_64.zip", "archive"),
            ("bonk-0.1.6-windows-x86_64-setup.exe", "installer"),
            ("bonk-0.1.6-macos-universal.dmg", "installer"),
            ("bonk_0.1.6-1_amd64.deb", "package"),
            ("bonk-cli_0.1.6-1_i386.deb", "package"),
            ("bonk-cli-0.1.6-1.x86_64.rpm", "package"),
            ("bonk-0.1.6-1-x86_64.pkg.tar.zst", "package"),
            ("bonk-0.1.14-freebsd-x86_64.pkg", "package"),
            ("bonk-cli-0.1.14-freebsd-i686.pkg", "package"),
            ("bonk-0.1.6-android-arm64.apk", "android"),
            ("SHA256SUMS", None),
            ("SHA256SUMS.asc", None),
            ("bonk-release-key.asc", None),
            ("bonk.json", None),
            ("bonk.rb", None),
            ("bonk.cdx.json", None),
            ("bonkos-bin.PKGBUILD", None),
            ("FantasmaGlad.Bonk.installer.yaml", None),
        ]
        for name, expected in cases:
            with self.subTest(name=name):
                self.assertEqual(counters.github_type(name), expected)

    def test_files_common_to_every_release_stay_apart(self):
        self.assertEqual(counters.github_key("v0.1.6", "bonk_0.1.6-1_amd64.deb"), "bonk_0.1.6-1_amd64.deb")
        self.assertEqual(counters.github_key("v0.1.6", "SHA256SUMS"), "v0.1.6/SHA256SUMS")
        self.assertNotEqual(counters.github_key("v0.1.0", "SHA256SUMS"), counters.github_key("v0.1.6", "SHA256SUMS"))

    def test_a_deleted_release_keeps_its_downloads(self):
        with tempfile.TemporaryDirectory() as root:
            ledger = Path(root)
            counters.keep_github(ledger, {"bonk-0.1.5-linux-x86_64.tar.gz": 40, "bonk_0.1.6-1_amd64.deb": 3})
            kept = counters.keep_github(ledger, {"bonk_0.1.6-1_amd64.deb": 5})
            self.assertEqual(kept, {"bonk-0.1.5-linux-x86_64.tar.gz": 40, "bonk_0.1.6-1_amd64.deb": 5})


class Ledger(unittest.TestCase):
    def test_one_total_for_the_badges_and_the_api(self):
        with tempfile.TemporaryDirectory() as root:
            ledger = Path(root)
            (ledger / "days").mkdir()
            for day, apt, homebrew in (("2026-11-28", 900, 4), ("2026-11-29", 450, 1)):
                counts = dict.fromkeys(counters.CHANNELS, 0) | {"apt": apt, "homebrew": homebrew}
                (ledger / "days" / f"{day}.json").write_text(json.dumps(counts))
            github = {
                "bonk-0.1.6-windows-x86_64-setup.exe": 30,
                "bonk-cli-0.1.6-linux-x86_64.tar.gz": 20,
                "v0.1.6/SHA256SUMS": 70,
                "v0.1.6/SHA256SUMS.asc": 40,
            }
            summary = counters.write_totals(ledger, github)
            self.assertEqual(summary["counted_until"], "2026-11-29")
            self.assertEqual((summary["schema_version"], summary["sampled"]), (1, ["total", "raw", "repositories", "channels"]))
            self.assertEqual((summary["github"]["total"], summary["repositories"], summary["total"]), (50, 1350, 1400))
            self.assertEqual(summary["channels"]["homebrew"], 5)
            self.assertEqual(summary["raw"], 50 + 110 + 1350)
            self.assertEqual(summary["github"]["all_files"], 50 + 110)
            self.assertEqual(json.loads((ledger / "downloads.json").read_text()), summary)
            messages = {name: json.loads((ledger / f"{name}.json").read_text())["message"] for name in ("total", "homebrew", "packages", "releases")}
            self.assertEqual(messages, {"total": "1.4k", "homebrew": "5", "packages": "1.4k", "releases": "160"})

    def test_a_network_or_server_failure_is_retried_a_client_error_is_not(self):
        server = urllib.error.HTTPError("u", 502, "bad gateway", {}, None)
        client = urllib.error.HTTPError("u", 404, "not found", {}, None)
        network = urllib.error.URLError("reset")
        cases = [
            ([network, {"ok": 1}], {"ok": 1}, 2),
            ([server, server, {"ok": 2}], {"ok": 2}, 3),
            ([client], urllib.error.HTTPError, 1),
            ([network, network, network], urllib.error.URLError, 3),
        ]
        request = counters.urllib.request.Request("https://h/")
        for answers, expected, calls in cases:
            with mock.patch.object(counters, "fetch_json", side_effect=answers) as fetch:
                if isinstance(expected, type):
                    with self.assertRaises(expected):
                        counters.read_json(request, wait=0)
                else:
                    self.assertEqual(counters.read_json(request, wait=0), expected)
            self.assertEqual(fetch.call_count, calls, answers)

    def test_only_finished_days_not_yet_counted(self):
        with tempfile.TemporaryDirectory() as root:
            ledger = Path(root)
            (ledger / "days").mkdir()
            (ledger / "days" / "2026-11-27.json").write_text("{}")
            days = counters.days_to_count(ledger, datetime.date(2026, 11, 29))
            self.assertEqual((days[0], days[-1]), ("2026-10-30", "2026-11-28"))
            self.assertNotIn("2026-11-27", days)
            self.assertEqual(len(days), counters.KEPT_DAYS - 1)


class Compact(unittest.TestCase):
    def test_short_display(self):
        for number, text in ((7, "7"), (1000, "1k"), (1799, "1.8k"), (2_500_000, "2.5M")):
            self.assertEqual(counters.compact(number), text)


if __name__ == "__main__":
    unittest.main()
