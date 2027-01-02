// SPDX-License-Identifier: MIT
// SPDX-FileCopyrightText: 2026 FantasmaGlad
import type { Text } from "./text";

export const FR: Text = {
  lang: "fr",
  copy: ["Copier", "Copié"],
  title: "Paquets de Bonk",
  description:
    "Dépôts APT, DNF, Zypper, pacman et pkg FreeBSD signés pour Bonk, commandes Portage et Homebrew, manifestes Scoop, dépôt Termux signé et scripts d'installation.",
  lead: "Dépôts de paquets signés pour Bonk.",
  key: "Clé de signature :",
  fingerprint: "Empreinte :",
  pkgKey: "Clé de pkg sous FreeBSD :",
  notes: {
    pacman: "x86 sous Arch Linux 32.",
    freebsd: "En root. x86 sous FreeBSD 14 seulement.",
    portage:
      "Demande eselect, de app-eselect/eselect-repository. x86 exige SSE2. Les paquets sont en test : --autounmask propose le changement de mot-clé, dispatch-conf l'accepte, puis la même commande installe.",
    homebrew: "Mac Intel : macOS 12 à 26.",
    termux: "Sans root, en ligne de commande seule, avec l'application Termux:API.",
  },
  steps: { install: "Installer", update: "Mettre à jour", remove: "Désinstaller" },
  scriptsTitle: "Scripts d'installation",
  scripts:
    "Sans fenêtre ni gestionnaire de paquets, sous Linux, macOS ou Windows. Sous Termux, le premier ajoute le dépôt APT signé de Bonk pour Termux et installe bonk par pkg. Sous FreeBSD, en root, le premier, lu par fetch -o - au lieu de curl -fsSL, configure le dépôt pkg signé et y installe bonk. Ailleurs, il leur faut gpg, gh connecté (gh auth login) ou cosign (avec jq pour install.sh) pour authentifier la version publiée, et ils s'arrêtent sans aucun d'eux ; BONK_INSECURE=1, donné au shell qui lance le script, installe sans ce contrôle :",
  scriptsRemove:
    "Pour désinstaller, retirez aussi la ligne PATH qu'install.sh a ajoutée à ~/.zshrc, ~/.bashrc, ~/.bash_profile ou ~/.profile, ou %LOCALAPPDATA%\\Programs\\Bonk du Path de l'utilisateur pour install.ps1. Sous Termux et FreeBSD, mettez à jour et désinstallez avec les commandes de leur section.",
  cli: "Remplacez bonk par bonk-cli, ou bonk-bin par bonk-cli-bin sous Portage, pour la version en ligne de commande seule. Les deux installent la commande bonk : APT, Zypper, pacman et pkg sous FreeBSD remplacent l'un par l'autre, DNF avec --allowerasing ; avec Portage, Homebrew et Scoop, retirez l'autre d'abord.",
  version: "Version publiée",
  links: [
    ["https://docs.bonk-os.app", "Documentation"],
    ["https://catalog.bonk-os.app", "Catalogue"],
    ["https://discord.bonk-os.app", "Robot Discord"],
    ["https://bonk-os.app/fr/install/", "Installer"],
    ["https://security.bonk-os.app/fr/", "Sécurité"],
  ],
};
