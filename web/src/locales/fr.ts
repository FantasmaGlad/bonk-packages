import type { Text } from "./text";

export const FR: Text = {
  lang: "fr",
  copy: ["Copier", "Copié"],
  path: "/fr/",
  title: "Paquets de Bonk",
  description:
    "Dépôts APT, DNF, Zypper et pacman signés pour Bonk, avec Scoop et les scripts d'installation.",
  lead: "Dépôts de paquets signés pour Bonk.",
  key: "Clé de signature :",
  fingerprint: "Empreinte :",
  others: "macOS 12+ (Homebrew), Windows 10+ (Scoop)",
  scripts:
    "Sans fenêtre ni gestionnaire de paquets, sous Linux, macOS ou Windows ; sous Termux (Android, sans root), le premier après pkg install termux-api. Ils demandent gpg, gh ou cosign pour contrôler la release :",
  cli: "Remplacez bonk par bonk-cli pour la version sans fenêtre. Les deux installent la commande bonk : APT, DNF, Zypper et pacman remplacent l'un par l'autre ; avec Scoop, retirez l'autre d'abord.",
  links: [
    ["https://bonk-os.app/install/?lang=fr", "Installer"],
    ["https://security.bonk-os.app/fr/", "Sécurité"],
  ],
  other: { href: "/", lang: "en", label: "English" },
};
