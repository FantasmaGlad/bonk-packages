import type { Text } from "./text";

export const EN: Text = {
  lang: "en",
  copy: ["Copy", "Copied"],
  path: "/",
  title: "Bonk packages",
  description:
    "Signed APT, DNF, Zypper, pacman, FreeBSD pkg and Termux repositories for Bonk, plus Scoop and install scripts.",
  lead: "Signed package repositories for Bonk.",
  key: "Signing key:",
  fingerprint: "Fingerprint:",
  others: "macOS 12+ (Homebrew), Windows 10+ (Scoop)",
  scripts:
    "Without a window or package manager, on Linux, macOS or Windows; on Termux (Android, without root), the first one after pkg install termux-api; on FreeBSD, as root, the first one, read with fetch -o - in place of curl -fsSL, sets up the signed pkg repository and installs bonk from it. Elsewhere they check the release with gpg, with gh signed in (gh auth login), or with cosign (and jq for install.sh):",
  cli: "Replace bonk with bonk-cli for the command line only build. Both install the bonk command: APT, DNF, Zypper, pacman and pkg replace one with the other; with Homebrew and Scoop, remove the other first.",
  links: [
    ["https://bonk-os.app/install/", "Install"],
    ["https://security.bonk-os.app", "Security"],
  ],
  other: { href: "/fr/", lang: "fr", label: "Français" },
};
