// SPDX-License-Identifier: MIT
// SPDX-FileCopyrightText: 2026 FantasmaGlad
import { FINGERPRINT, SITE } from "./links";

export type ChannelId =
  "apt" | "dnf" | "zypper" | "pacman" | "freebsd" | "portage" | "homebrew" | "scoop" | "termux";

export const SECTIONS = { keys: "keys", scripts: "scripts" } as const;

export type Anchor = ChannelId | (typeof SECTIONS)[keyof typeof SECTIONS];

export const STEPS = ["install", "update", "remove"] as const;

export type Step = (typeof STEPS)[number];

export type Steps = Record<Step, string>;

export type Channel = Steps & {
  id: ChannelId;
  name: string;
  systems: string;
  architectures: string[];
};

const WITHOUT_X86 = ["x86_64", "ARM64", "RISC-V"];

const ALL = ["x86", ...WITHOUT_X86];

const REMOVE_RPM_KEY = `sudo rpm -e $(rpm -qa 'gpg-pubkey*' | grep -i ${FINGERPRINT.slice(-8).toLowerCase()})`;

const UNIX_SCRIPT = `curl -fsSL ${SITE}/install.sh | sh`;

const WINDOWS_SCRIPT = `irm ${SITE}/install.ps1 | iex`;

export const CHANNELS: Channel[] = [
  {
    id: "apt",
    name: "APT",
    systems: "Debian, Ubuntu, Mint",
    architectures: ALL,
    install: `sudo install -d /etc/apt/keyrings
curl -fsSL ${SITE}/bonk.gpg | sudo tee /etc/apt/keyrings/bonk.gpg > /dev/null
echo "deb [signed-by=/etc/apt/keyrings/bonk.gpg] ${SITE}/debian stable main" | sudo tee /etc/apt/sources.list.d/bonk.list
sudo apt update && sudo apt install bonk`,
    update: "sudo apt update && sudo apt upgrade bonk",
    remove: `sudo apt remove bonk
sudo rm /etc/apt/sources.list.d/bonk.list /etc/apt/keyrings/bonk.gpg`,
  },
  {
    id: "dnf",
    name: "DNF",
    systems: "Fedora, RHEL, Rocky, Alma",
    architectures: WITHOUT_X86,
    install: `sudo curl -fsSL ${SITE}/rpm/bonk.repo -o /etc/yum.repos.d/bonk.repo
sudo dnf install bonk`,
    update: "sudo dnf upgrade bonk",
    remove: `sudo dnf remove bonk
sudo rm /etc/yum.repos.d/bonk.repo
${REMOVE_RPM_KEY}`,
  },
  {
    id: "zypper",
    name: "Zypper",
    systems: "openSUSE, SLES",
    architectures: ALL,
    install: `sudo rpm --import ${SITE}/bonk.asc
sudo zypper addrepo ${SITE}/rpm/bonk.repo
sudo zypper refresh && sudo zypper install bonk`,
    update: "sudo zypper update bonk",
    remove: `sudo zypper remove bonk
sudo zypper removerepo bonk
${REMOVE_RPM_KEY}`,
  },
  {
    id: "pacman",
    name: "pacman",
    systems: "Arch, Manjaro",
    architectures: ALL,
    install: `curl -fsSL ${SITE}/bonk.asc | sudo pacman-key --add -
sudo pacman-key --lsign-key ${FINGERPRINT}
printf '\\n[bonk]\\nSigLevel = Required\\nServer = ${SITE}/arch/$arch\\n' | sudo tee -a /etc/pacman.conf
sudo pacman -Syu bonk`,
    update: "sudo pacman -Syu",
    remove: `sudo pacman -R bonk
sudo sed -i '/^\\[bonk\\]$/,/^Server *=/d' /etc/pacman.conf
sudo pacman-key --delete ${FINGERPRINT}`,
  },
  {
    id: "freebsd",
    name: "pkg",
    systems: "FreeBSD 14+",
    architectures: ALL,
    install: `mkdir -p /usr/local/etc/pkg/keys /usr/local/etc/pkg/repos
fetch -o /usr/local/etc/pkg/keys/bonk.pub ${SITE}/bonk-pkg.pub
printf 'bonk: { url: "%s", signature_type: "pubkey", pubkey: "/usr/local/etc/pkg/keys/bonk.pub", enabled: yes }\\n' "${SITE}/freebsd/$(uname -p)" > /usr/local/etc/pkg/repos/bonk.conf
pkg install bonk`,
    update: "pkg upgrade bonk",
    remove: `pkg delete bonk
rm /usr/local/etc/pkg/repos/bonk.conf /usr/local/etc/pkg/keys/bonk.pub`,
  },
  {
    id: "portage",
    name: "Portage",
    systems: "Gentoo",
    architectures: ALL,
    install: `sudo eselect repository add bonk git https://github.com/FantasmaGlad/bonk-overlay.git
sudo emaint sync --repo bonk
sudo emerge --autounmask sys-apps/bonk-bin`,
    update: "sudo emaint sync --repo bonk && sudo emerge --update sys-apps/bonk-bin",
    remove: `sudo emerge --unmerge sys-apps/bonk-bin
sudo eselect repository remove -f bonk`,
  },
  {
    id: "homebrew",
    name: "Homebrew",
    systems: "macOS 12+, Linux",
    architectures: ["x86_64", "ARM64"],
    install: "brew install fantasmaglad/bonk/bonk",
    update: "brew upgrade bonk",
    remove: `brew uninstall bonk
brew untap fantasmaglad/bonk`,
  },
  {
    id: "scoop",
    name: "Scoop",
    systems: "Windows 10+",
    architectures: ["x86", "x86_64", "ARM64"],
    install: `scoop install ${SITE}/scoop/bonk.json`,
    update: `scoop uninstall bonk; scoop install ${SITE}/scoop/bonk.json`,
    remove: "scoop uninstall bonk",
  },
  {
    id: "termux",
    name: "Termux",
    systems: "Android",
    architectures: ["x86_64", "ARM64"],
    install: UNIX_SCRIPT,
    update: "pkg upgrade",
    remove: `pkg uninstall bonk
rm "$PREFIX/etc/apt/sources.list.d/bonk.list" "$PREFIX/etc/apt/trusted.gpg.d/bonk.asc"`,
  },
];

export const SCRIPTS: Steps[] = [
  { install: UNIX_SCRIPT, update: UNIX_SCRIPT, remove: "rm ~/.local/bin/bonk" },
  {
    install: WINDOWS_SCRIPT,
    update: WINDOWS_SCRIPT,
    remove: 'Remove-Item -Recurse "$env:LOCALAPPDATA\\Programs\\Bonk"',
  },
];

export const ANCHORS: Anchor[] = [SECTIONS.keys, ...CHANNELS.map(({ id }) => id), SECTIONS.scripts];
