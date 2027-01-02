// SPDX-License-Identifier: MIT
// SPDX-FileCopyrightText: 2026 FantasmaGlad
import type { Text } from "./text";

export const ES: Text = {
  lang: "es",
  copy: ["Copiar", "Copiado"],
  title: "Paquetes de Bonk",
  description:
    "Repositorios firmados de APT, DNF, Zypper, pacman y pkg de FreeBSD para Bonk, comandos de Portage y Homebrew, manifiestos de Scoop, un repositorio firmado para Termux y scripts de instalación.",
  lead: "Repositorios de paquetes firmados para Bonk.",
  key: "Clave de firma:",
  fingerprint: "Huella:",
  pkgKey: "Clave de pkg en FreeBSD:",
  notes: {
    pacman: "x86 en Arch Linux 32.",
    freebsd: "Como root. x86 solo en FreeBSD 14.",
    portage:
      "Necesita eselect, de app-eselect/eselect-repository. x86 requiere SSE2. Los paquetes están marcados para pruebas: --autounmask propone el cambio de palabra clave, dispatch-conf lo acepta y, después, el mismo comando instala.",
    homebrew: "Mac Intel: macOS 12 a 26.",
    termux: "Sin root, solo en la línea de comandos, con la aplicación Termux:API.",
  },
  steps: { install: "Instalar", update: "Actualizar", remove: "Desinstalar" },
  scriptsTitle: "Scripts de instalación",
  scripts:
    "Sin ventana ni gestor de paquetes, en Linux, macOS o Windows. En Termux, el primero añade el repositorio APT firmado de Bonk para Termux e instala bonk con pkg. En FreeBSD, como root, el primero, leído con fetch -o - en lugar de curl -fsSL, configura el repositorio pkg firmado e instala bonk desde él. En otros sistemas necesitan gpg, gh con sesión iniciada (gh auth login) o cosign (con jq para install.sh) para autenticar la versión publicada, y se detienen si no tienen ninguno; BONK_INSECURE=1, dado al shell que ejecuta el script, instala sin esta comprobación:",
  scriptsRemove:
    "Para desinstalar, elimine también la línea PATH que install.sh añadió a ~/.zshrc, ~/.bashrc, ~/.bash_profile o ~/.profile, o %LOCALAPPDATA%\\Programs\\Bonk de la Path del usuario en el caso de install.ps1. En Termux y FreeBSD, actualice y desinstale con los comandos de su sección.",
  cli: "Sustituya bonk por bonk-cli, o bonk-bin por bonk-cli-bin en Portage, para la versión solo de línea de comandos. Ambos instalan el comando bonk: APT, Zypper, pacman y pkg de FreeBSD los sustituyen uno por otro, DNF con --allowerasing; con Portage, Homebrew y Scoop, retire primero el otro.",
  version: "Versión publicada",
  links: [
    ["https://docs.bonk-os.app", "Documentación"],
    ["https://catalog.bonk-os.app", "Catálogo"],
    ["https://discord.bonk-os.app", "Bot de Discord"],
    ["https://bonk-os.app/es/install/", "Instalar"],
    ["https://security.bonk-os.app/es/", "Seguridad"],
  ],
};
