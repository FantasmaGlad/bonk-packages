<p align="center">
  <img src="docs/icons/linux.svg" width="96" height="96" alt="Linux">
</p>

<h1 align="center">bonk-packages</h1>

<p align="center">
  Signed APT, DNF, Zypper and pacman repositories, Scoop manifests and install scripts for Bonk.
</p>

<p align="center">
  <a href="https://packages.bonk-os.app">packages.bonk-os.app</a>,
  <a href="https://packages.bonk-os.app/bonk.asc">Signing key</a>,
  <a href="https://bonk-os.app/install/">Install</a>,
  <a href="https://packages.bonk-os.app/fr/">Français</a>
</p>

<p align="center">
  <img src="docs/icons/gitlab.svg" width="16" height="16" valign="middle" alt="GitLab">&nbsp;Backup copy: <a href="https://gitlab.com/FantasmaGlad/bonk-packages">gitlab.com/FantasmaGlad/bonk-packages</a>
</p>

<p align="center">
  <a href="https://github.com/FantasmaGlad/bonk-packages/actions/workflows/publish.yml"><img src="https://github.com/FantasmaGlad/bonk-packages/actions/workflows/publish.yml/badge.svg?branch=main" alt="Publish"></a>
  <a href="https://packages.bonk-os.app"><img src="https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2FFantasmaGlad%2Fbonk-packages%2Fcounters%2Fpackages.json" alt="Downloads"></a>
</p>

## Key

RSA 4096, valid until 2031-10-30, at <https://packages.bonk-os.app/bonk.asc>:

```text
8DE6 80FF BE47 5B66 3E8B  019A 7578 66E3 4D67 014B
```

## Repositories

Setup commands for each manager, and the install scripts for `bonk-cli` alone: [bonk-os.app/install](https://bonk-os.app/install/). `bonk-cli` is Bonk without its window; both packages install the `bonk` command.

| Repository | x86 | x86_64 | ARM64 | RISC-V | Requirements |
| :--- | :--- | :--- | :--- | :--- | :--- |
| <img src="docs/icons/debian.svg" width="20" height="20" valign="middle" alt="Debian">&nbsp;**APT** | `bonk-cli` | `bonk`, `bonk-cli` | `bonk`, `bonk-cli` | Upcoming | Debian, Ubuntu |
| <img src="docs/icons/fedora.svg" width="20" height="20" valign="middle" alt="Fedora">&nbsp;**DNF** |  | `bonk`, `bonk-cli` | `bonk`, `bonk-cli` | Upcoming | Fedora, RHEL |
| <img src="docs/icons/opensuse.svg" width="20" height="20" valign="middle" alt="openSUSE">&nbsp;**Zypper** |  | `bonk`, `bonk-cli` | `bonk`, `bonk-cli` | Upcoming | openSUSE, SLES |
| <img src="docs/icons/arch.svg" width="20" height="20" valign="middle" alt="Arch Linux">&nbsp;**pacman** |  | `bonk`, `bonk-cli` |  | Upcoming | Arch Linux |
| <img src="docs/icons/windows.svg" width="20" height="20" valign="middle" alt="Windows">&nbsp;**Scoop** | `bonk`, `bonk-cli` | `bonk`, `bonk-cli` | `bonk`, `bonk-cli` |  | Windows 10+ |
| <img src="docs/icons/android.svg" width="20" height="20" valign="middle" alt="Android">&nbsp;**Termux** |  | `bonk-cli` | `bonk-cli` |  | Termux:API |

## Latest files

Each file of the latest release keeps a stable address, its name without the version, such as <https://packages.bonk-os.app/download/SHA256SUMS>.

## License

View-only, all rights reserved: [LICENSE](LICENSE).

Report a vulnerability as described in [SECURITY.md](docs/SECURITY.md). Contributions: [CONTRIBUTING.md](docs/CONTRIBUTING.md).

## Related repositories

| Repository | Content |
| :--- | :--- |
| <img src="docs/icons/bonk.png" width="20" height="20" valign="middle" alt="Bonk">&nbsp;**[Bonk](https://github.com/FantasmaGlad/Bonk)** | application |
| <img src="docs/icons/bonk.png" width="20" height="20" valign="middle" alt="BonkWeb">&nbsp;**[BonkWeb](https://github.com/FantasmaGlad/BonkWeb)** | website |
| <img src="docs/icons/bonk.png" width="20" height="20" valign="middle" alt="bonk-catalog">&nbsp;**[bonk-catalog](https://github.com/FantasmaGlad/bonk-catalog)** | image catalog |
| <img src="docs/icons/homebrew.svg" width="20" height="20" valign="middle" alt="homebrew-bonk">&nbsp;**[homebrew-bonk](https://github.com/FantasmaGlad/homebrew-bonk)** | Homebrew tap |
| <img src="docs/icons/bonk.png" width="20" height="20" valign="middle" alt="bonk-security">&nbsp;**[bonk-security](https://github.com/FantasmaGlad/bonk-security)** | security site |
| <img src="docs/icons/bonk-collaboration.png" width="20" height="20" valign="middle" alt="bonk-collaboration">&nbsp;**[bonk-collaboration](https://github.com/FantasmaGlad/bonk-collaboration)** | project documentation and work tracking |

## Related websites

| Site | Content |
| :--- | :--- |
| <img src="docs/icons/bonk.png" width="20" height="20" valign="middle" alt="bonk-os.app">&nbsp;**[bonk-os.app](https://bonk-os.app)** | website, downloads and guide |
| <img src="docs/icons/bonk.png" width="20" height="20" valign="middle" alt="catalog.bonk-os.app">&nbsp;**[catalog.bonk-os.app](https://catalog.bonk-os.app)** | image catalog |
| <img src="docs/icons/bonk.png" width="20" height="20" valign="middle" alt="packages.bonk-os.app">&nbsp;**[packages.bonk-os.app](https://packages.bonk-os.app)** | package repositories |
| <img src="docs/icons/bonk.png" width="20" height="20" valign="middle" alt="security.bonk-os.app">&nbsp;**[security.bonk-os.app](https://security.bonk-os.app)** | security reports |
| <img src="docs/icons/bonk-collaboration.png" width="20" height="20" valign="middle" alt="docs.bonk-os.app">&nbsp;**[docs.bonk-os.app](https://docs.bonk-os.app)** | project documentation and work tracking |
