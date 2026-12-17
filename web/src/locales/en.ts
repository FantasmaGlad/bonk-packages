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
      "Needs eselect from app-eselect/eselect-repository. x86 requires SSE2. The packages are keyworded for testing: --autounmask proposes the keyword change, dispatch-conf accepts it, then the same command installs. =sys-apps/bonk-9999 builds the main branch on the machine.",
    homebrew: "Intel Macs: macOS 12 to 26.",
    termux: "Without root, command line only, with the Termux:API app.",
  },
  scriptsTitle: "Install scripts",
  scripts:
    "Without a window or package manager, on Linux, macOS or Windows. On Termux, the first one adds the signed APT repository of Termux and installs bonk with pkg. On FreeBSD, as root, the first one, read with fetch -o - in place of curl -fsSL, sets up the signed pkg repository and installs bonk from it. Elsewhere they check the release with gpg, with gh signed in (gh auth login), or with cosign (and jq for install.sh):",
  cli: "Replace bonk with bonk-cli, or bonk-bin with bonk-cli-bin on Portage, for the command line only build. Both install the bonk command: APT, Zypper, pacman and FreeBSD pkg replace one with the other, DNF with --allowerasing; with Homebrew, Scoop and Portage, remove the other first.",
  links: [
    ["https://bonk-os.app/install/", "Install"],
    ["https://security.bonk-os.app", "Security"],
  ],
  other: { href: "/fr/", lang: "fr", label: "Français" },
};
