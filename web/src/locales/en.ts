// SPDX-License-Identifier: MIT
// SPDX-FileCopyrightText: 2026 FantasmaGlad
import type { Text } from "./text";

export const EN: Text = {
  lang: "en",
  copy: ["Copy", "Copied"],
  title: "Bonk packages",
  description:
    "Signed APT, DNF, Zypper, pacman and FreeBSD pkg repositories for Bonk, the Portage and Homebrew commands, Scoop manifests, a signed Termux repository and install scripts.",
  lead: "Signed package repositories for Bonk.",
  key: "Signing key:",
  fingerprint: "Fingerprint:",
  pkgKey: "FreeBSD pkg key:",
  notes: {
    pacman: "x86 on Arch Linux 32.",
    freebsd: "As root. x86 on FreeBSD 14 only.",
    portage:
      "Needs eselect from app-eselect/eselect-repository. x86 requires SSE2. The packages are keyworded for testing: --autounmask proposes the keyword change, dispatch-conf accepts it, then the same command installs.",
    homebrew: "Intel Macs: macOS 12 to 26.",
    termux: "Without root, command line only, with the Termux:API app.",
  },
  steps: { install: "Install", update: "Update", remove: "Uninstall" },
  scriptsTitle: "Install scripts",
  scripts:
    "Without a window or package manager, on Linux, macOS or Windows. On Termux, the first one adds Bonk's signed APT repository for Termux and installs bonk with pkg. On FreeBSD, as root, the first one, read with fetch -o - in place of curl -fsSL, sets up the signed pkg repository and installs bonk from it. Elsewhere they need one of gpg, gh signed in (gh auth login) or cosign (with jq for install.sh) to authenticate the release, and stop without any of them; BONK_INSECURE=1, set for the shell that runs the script, installs without this check:",
  scriptsRemove:
    "To uninstall, also remove the PATH line that install.sh added to ~/.zshrc, ~/.bashrc, ~/.bash_profile or ~/.profile, or %LOCALAPPDATA%\\Programs\\Bonk from the user Path for install.ps1. On Termux and FreeBSD, update and uninstall with the commands of their sections.",
  cli: "Replace bonk with bonk-cli, or bonk-bin with bonk-cli-bin on Portage, for the command line only build. Both install the bonk command: APT, Zypper, pacman and FreeBSD pkg replace one with the other, DNF with --allowerasing; with Portage, Homebrew and Scoop, remove the other first.",
  version: "Published version",
  links: [
    ["https://docs.bonk-os.app", "Documentation"],
    ["https://catalog.bonk-os.app", "Catalog"],
    ["https://discord.bonk-os.app", "Discord bot"],
    ["https://bonk-os.app/install/", "Install"],
    ["https://security.bonk-os.app", "Security"],
  ],
};
