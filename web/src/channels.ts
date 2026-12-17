import { FINGERPRINT, SITE } from "./links";

export type ChannelId =
  | "apt"
  | "dnf"
  | "zypper"
  | "pacman"
  | "freebsd"
  | "portage"
  | "homebrew"
  | "scoop"
  | "termux";

export const SECTIONS = { keys: "keys", scripts: "scripts" } as const;

export type Anchor = ChannelId | (typeof SECTIONS)[keyof typeof SECTIONS];

export type Channel = {
  id: ChannelId;
  name: string;
  systems: string;
  architectures: string[];
  commands: string;
};

const ALL = ["x86", "x86_64", "ARM64", "RISC-V"];

export const CHANNELS: Channel[] = [
  {
    id: "apt",
    name: "APT",
    systems: "Debian, Ubuntu",
    architectures: ALL,
    commands: `sudo install -d /etc/apt/keyrings
curl -fsSL ${SITE}/bonk.gpg | sudo tee /etc/apt/keyrings/bonk.gpg > /dev/null
echo "deb [signed-by=/etc/apt/keyrings/bonk.gpg] ${SITE}/debian stable main" | sudo tee /etc/apt/sources.list.d/bonk.list
sudo apt update && sudo apt install bonk`,
  },
  {
    id: "dnf",
    name: "DNF",
    systems: "Fedora, RHEL",
    architectures: ALL,
    commands: `sudo curl -fsSL ${SITE}/rpm/bonk.repo -o /etc/yum.repos.d/bonk.repo
sudo dnf install bonk`,
  },
  {
    id: "zypper",
    name: "Zypper",
    systems: "openSUSE",
    architectures: ALL,
    commands: `sudo rpm --import ${SITE}/bonk.asc
sudo zypper addrepo ${SITE}/rpm/bonk.repo
sudo zypper refresh && sudo zypper install bonk`,
  },
  {
    id: "pacman",
    name: "pacman",
    systems: "Arch Linux",
    architectures: ALL,
    commands: `curl -fsSL ${SITE}/bonk.asc | sudo pacman-key --add -
sudo pacman-key --lsign-key ${FINGERPRINT}
printf '\\n[bonk]\\nSigLevel = Required\\nServer = ${SITE}/arch/$arch\\n' | sudo tee -a /etc/pacman.conf
sudo pacman -Syu bonk`,
  },
  {
    id: "freebsd",
    name: "pkg",
    systems: "FreeBSD 14+",
    architectures: ALL,
    commands: `mkdir -p /usr/local/etc/pkg/keys /usr/local/etc/pkg/repos
fetch -o /usr/local/etc/pkg/keys/bonk.pub ${SITE}/bonk-pkg.pub
printf 'bonk: { url: "%s", signature_type: "pubkey", pubkey: "/usr/local/etc/pkg/keys/bonk.pub", enabled: yes }\\n' "${SITE}/freebsd/$(uname -p)" > /usr/local/etc/pkg/repos/bonk.conf
pkg install bonk`,
  },
  {
    id: "portage",
    name: "Portage",
    systems: "Gentoo",
    architectures: ALL,
    commands: `sudo eselect repository add bonk git https://github.com/FantasmaGlad/bonk-overlay.git
sudo emaint sync --repo bonk
sudo emerge --autounmask sys-apps/bonk-bin`,
  },
  {
    id: "homebrew",
    name: "Homebrew",
    systems: "macOS 12+, Linux",
    architectures: ["x86_64", "ARM64"],
    commands: "brew install fantasmaglad/bonk/bonk",
  },
  {
    id: "scoop",
    name: "Scoop",
    systems: "Windows 10+",
    architectures: ["x86", "x86_64", "ARM64"],
    commands: `scoop install ${SITE}/scoop/bonk.json`,
  },
  {
    id: "termux",
    name: "Termux",
    systems: "Android",
    architectures: ["x86_64", "ARM64"],
    commands: `pkg install termux-api
curl -fsSL ${SITE}/install.sh | sh`,
  },
];

export const SCRIPTS = [`curl -fsSL ${SITE}/install.sh | sh`, `irm ${SITE}/install.ps1 | iex`];

export const ANCHORS: Anchor[] = [SECTIONS.keys, ...CHANNELS.map(({ id }) => id), SECTIONS.scripts];
