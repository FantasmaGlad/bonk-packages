import type { Text } from "./text";

export const FR: Text = {
  lang: "fr",
  copy: ["Copier", "Copié"],
  path: "/fr/",
  title: "Paquets de Bonk",
  description:
    "Dépôts APT, DNF, Zypper, pacman, pkg FreeBSD et Termux signés pour Bonk, avec Scoop et les scripts d'installation.",
  lead: "Dépôts de paquets signés pour Bonk.",
  key: "Clé de signature :",
  fingerprint: "Empreinte :",
  others: "macOS 12+ (Homebrew), Windows 10+ (Scoop)",
  scripts:
    "Sans fenêtre ni gestionnaire de paquets, sous Linux, macOS ou Windows ; sous Termux (Android, sans root), le premier après pkg install termux-api ; sous FreeBSD, en root, le premier, lu par fetch -o - au lieu de curl -fsSL, configure le dépôt pkg signé et y installe bonk. Ailleurs, ils contrôlent la version publiée avec gpg, avec gh connecté (gh auth login) ou avec cosign (et jq pour install.sh) :",
  cli: "Remplacez bonk par bonk-cli pour la version en ligne de commande seule. Les deux installent la commande bonk : APT, DNF, Zypper, pacman et pkg remplacent l'un par l'autre ; avec Homebrew et Scoop, retirez l'autre d'abord.",
  links: [
    ["https://bonk-os.app/install/?lang=fr", "Installer"],
    ["https://security.bonk-os.app/fr/", "Sécurité"],
  ],
  other: { href: "/", lang: "en", label: "English" },
};
