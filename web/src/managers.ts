import { FINGERPRINT, SITE } from "./links";

/** Package manager name and the commands that add the repository and install Bonk. */
export const MANAGERS: [string, string][] = [
  [
    "Debian, Ubuntu (APT)",
    `sudo install -d /etc/apt/keyrings
curl -fsSL ${SITE}/bonk.gpg | sudo tee /etc/apt/keyrings/bonk.gpg > /dev/null
echo "deb [signed-by=/etc/apt/keyrings/bonk.gpg] ${SITE}/debian stable main" | sudo tee /etc/apt/sources.list.d/bonk.list
sudo apt update && sudo apt install bonk`,
  ],
  [
    "Fedora, RHEL (DNF)",
    `sudo curl -fsSL ${SITE}/rpm/bonk.repo -o /etc/yum.repos.d/bonk.repo
sudo dnf install bonk`,
  ],
  [
    "openSUSE (Zypper)",
    `sudo rpm --import ${SITE}/bonk.asc
sudo zypper addrepo ${SITE}/rpm/bonk.repo
sudo zypper refresh && sudo zypper install bonk`,
  ],
  [
    "Arch Linux (pacman)",
    `curl -fsSL ${SITE}/bonk.asc | sudo pacman-key --add -
sudo pacman-key --lsign-key ${FINGERPRINT}
printf '\\n[bonk]\\nSigLevel = Required\\nServer = ${SITE}/arch/$arch\\n' | sudo tee -a /etc/pacman.conf
sudo pacman -Syu bonk`,
  ],
  [
    "FreeBSD (pkg), root",
    `mkdir -p /usr/local/etc/pkg/keys /usr/local/etc/pkg/repos
fetch -o /usr/local/etc/pkg/keys/bonk.pub ${SITE}/bonk-pkg.pub
printf 'bonk: { url: "%s", signature_type: "pubkey", pubkey: "/usr/local/etc/pkg/keys/bonk.pub", enabled: yes }\\n' "${SITE}/freebsd/$(uname -p)" > /usr/local/etc/pkg/repos/bonk.conf
pkg install bonk`,
  ],
];
