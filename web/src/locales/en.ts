import type { Text } from "./text";

export const EN: Text = {
  lang: "en",
  copy: ["Copy", "Copied"],
  path: "/",
  title: "Bonk packages",
  description:
    "Signed APT, DNF, Zypper, pacman, FreeBSD pkg and Termux repositories for Bonk, Scoop manifests, install scripts, and the Homebrew and Portage commands.",
  lead: "Signed package repositories for Bonk.",
  key: "Signing key:",
  fingerprint: "Fingerprint:",
  pkgKey: "FreeBSD pkg key:",
  notes: {
    freebsd: "As root. x86 on FreeBSD 14 only.",
    portage:
      "x86 requires SSE2. The packages are keyworded for testing: --autounmask proposes the keyword change, dispatch-conf accepts it, then the same command installs. =sys-apps/bonk-9999 builds the main branch on the machine.",
    termux: "Without root, command line only, with the Termux:API app.",
  },
  scriptsTitle: "Install scripts",
  scripts:
    "Without a window or package manager, on Linux, macOS or Windows. On Termux, and on FreeBSD as root, the first one sets up the signed pkg repository and installs bonk from it; FreeBSD reads it with fetch -o - in place of curl -fsSL. Elsewhere they check the release with gpg, with gh signed in (gh auth login), or with cosign (and jq for install.sh):",
  cli: "Replace bonk with bonk-cli, or bonk-bin with bonk-cli-bin on Portage, for the command line only build. Both install the bonk command: APT, DNF, Zypper, pacman and FreeBSD pkg replace one with the other; with Homebrew, Scoop and Portage, remove the other first.",
  links: [
    ["https://bonk-os.app/install/", "Install"],
    ["https://security.bonk-os.app", "Security"],
  ],
  other: { href: "/fr/", lang: "fr", label: "Français" },
};
