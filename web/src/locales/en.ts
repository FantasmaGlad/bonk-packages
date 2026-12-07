import type { Text } from "./text";

export const EN: Text = {
  lang: "en",
  copy: ["Copy", "Copied"],
  path: "/",
  title: "Bonk packages",
  description:
    "Signed APT, DNF, Zypper and pacman repositories for Bonk, plus Scoop and install scripts.",
  lead: "Signed package repositories for Bonk.",
  key: "Signing key:",
  fingerprint: "Fingerprint:",
  others: "macOS 12+ (Homebrew), Windows 10+ (Scoop)",
  scripts:
    "Without a window or package manager, on Linux, macOS or Windows; on Termux (Android, without root), the first one after pkg install termux-api. They need gpg, gh or cosign to check the release:",
  cli: "Replace bonk with bonk-cli for the version without a window. Both install the bonk command: APT, DNF, Zypper and pacman replace one with the other; with Scoop, remove the other first.",
  links: [
    ["https://bonk-os.app/install/", "Install"],
    ["https://security.bonk-os.app", "Security"],
  ],
  other: { href: "/fr/", lang: "fr", label: "Français" },
};
