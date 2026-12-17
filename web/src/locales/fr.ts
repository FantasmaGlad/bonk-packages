import type { Text } from "./text";

export const FR: Text = {
  lang: "fr",
  copy: ["Copier", "Copié"],
  path: "/fr/",
  title: "Paquets de Bonk",
  description:
    "Dépôts APT, DNF, Zypper, pacman, pkg FreeBSD et Termux signés pour Bonk, manifestes Scoop, scripts d'installation, et les commandes Homebrew et Portage.",
  lead: "Dépôts de paquets signés pour Bonk.",
  key: "Clé de signature :",
  fingerprint: "Empreinte :",
  pkgKey: "Clé de pkg sous FreeBSD :",
  notes: {
    freebsd: "En root. x86 sous FreeBSD 14 seulement.",
    portage:
      "x86 exige SSE2. Les paquets sont en test : --autounmask propose le changement de mot-clé, dispatch-conf l'accepte, puis la même commande installe. =sys-apps/bonk-9999 construit la branche main sur la machine.",
    termux: "Sans root, en ligne de commande seule, avec l'application Termux:API.",
  },
  scriptsTitle: "Scripts d'installation",
  scripts:
    "Sans fenêtre ni gestionnaire de paquets, sous Linux, macOS ou Windows. Sous Termux, et sous FreeBSD en root, le premier configure le dépôt pkg signé et y installe bonk ; FreeBSD le lit par fetch -o - au lieu de curl -fsSL. Ailleurs, ils contrôlent la version publiée avec gpg, avec gh connecté (gh auth login) ou avec cosign (et jq pour install.sh) :",
  cli: "Remplacez bonk par bonk-cli, ou bonk-bin par bonk-cli-bin sous Portage, pour la version en ligne de commande seule. Les deux installent la commande bonk : APT, DNF, Zypper, pacman et pkg sous FreeBSD remplacent l'un par l'autre ; avec Homebrew, Scoop et Portage, retirez l'autre d'abord.",
  links: [
    ["https://bonk-os.app/install/?lang=fr", "Installer"],
    ["https://security.bonk-os.app/fr/", "Sécurité"],
  ],
  other: { href: "/", lang: "en", label: "English" },
};
