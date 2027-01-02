<p align="center">
  <img src="docs/icons/linux.svg" width="96" height="96" alt="Linux">
</p>

<h1 align="center">bonk-packages</h1>

<p align="center">
  Signed APT, DNF, Zypper, pacman and FreeBSD pkg repositories, Scoop manifests, a signed Termux repository and install scripts for Bonk.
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

The FreeBSD repositories are signed by an RSA 4096 key of their own, at <https://packages.bonk-os.app/bonk-pkg.pub>, SHA-256:

```text
b89dbd59658bdd42cb3adb6e526527d0b32651e592966712dc12b9425582f792
```

## Repositories

Setup commands for each repository: [packages.bonk-os.app](https://packages.bonk-os.app), also on [bonk-os.app/install](https://bonk-os.app/install/). On Linux, macOS and Windows, the [install scripts](https://packages.bonk-os.app/#scripts) install `bonk-cli` alone. `bonk-cli` is the command line only build; both packages install the `bonk` command. On Termux, the `bonk` package is the command line only build. On FreeBSD, `install.sh` sets up the pkg repository and installs `bonk`. The Homebrew formulas live in [homebrew-bonk](https://github.com/FantasmaGlad/homebrew-bonk). The Gentoo ebuilds live in [bonk-overlay](https://github.com/FantasmaGlad/bonk-overlay).

| Repository | Architectures | Packages |
| :--- | :--- | :--- |
| <img src="docs/icons/debian.svg" width="20" height="20" valign="middle" alt="Debian">&nbsp;**[APT](https://packages.bonk-os.app/#apt)**&nbsp;(Debian,&nbsp;Ubuntu,&nbsp;Mint) | x86, x86_64, ARM64, RISC-V | `bonk`, `bonk-cli` |
| <img src="docs/icons/fedora.svg" width="20" height="20" valign="middle" alt="Fedora">&nbsp;**[DNF](https://packages.bonk-os.app/#dnf)**&nbsp;(Fedora,&nbsp;RHEL,&nbsp;Rocky,&nbsp;Alma) | x86_64, ARM64, RISC-V | `bonk`, `bonk-cli` |
| <img src="docs/icons/opensuse.svg" width="20" height="20" valign="middle" alt="openSUSE">&nbsp;**[Zypper](https://packages.bonk-os.app/#zypper)**&nbsp;(openSUSE,&nbsp;SLES) | x86, x86_64, ARM64, RISC-V | `bonk`, `bonk-cli` |
| <img src="docs/icons/arch.svg" width="20" height="20" valign="middle" alt="Arch Linux">&nbsp;**[pacman](https://packages.bonk-os.app/#pacman)**&nbsp;(Arch,&nbsp;Manjaro) | x86 (Arch Linux 32), x86_64, ARM64, RISC-V | `bonk`, `bonk-cli` |
| <img src="docs/icons/freebsd.png" width="20" height="20" valign="middle" alt="FreeBSD">&nbsp;**[pkg](https://packages.bonk-os.app/#freebsd)**&nbsp;(FreeBSD&nbsp;14+) | x86 (FreeBSD 14), x86_64, ARM64, RISC-V | `bonk`, `bonk-cli` |
| <img src="docs/icons/gentoo.svg" width="20" height="20" valign="middle" alt="Gentoo">&nbsp;**[Portage](https://packages.bonk-os.app/#portage)**&nbsp;(Gentoo) | x86 (SSE2), x86_64, ARM64, RISC-V | `bonk-bin`, `bonk-cli-bin` |
| <img src="docs/icons/homebrew.svg" width="20" height="20" valign="middle" alt="Homebrew">&nbsp;**[Homebrew](https://packages.bonk-os.app/#homebrew)**&nbsp;(macOS&nbsp;12+,&nbsp;Linux) | x86_64, ARM64 | `bonk`, `bonk-cli` |
| <img src="docs/icons/windows.svg" width="20" height="20" valign="middle" alt="Windows">&nbsp;**[Scoop](https://packages.bonk-os.app/#scoop)**&nbsp;(Windows&nbsp;10+) | x86, x86_64, ARM64 | `bonk`, `bonk-cli` |
| <img src="docs/icons/termux.png" width="20" height="20" valign="middle" alt="Termux">&nbsp;**[Termux](https://packages.bonk-os.app/#termux)**&nbsp;(Android,&nbsp;Termux:API) | x86_64, ARM64 | `bonk` |

## Latest files

Each file of the latest release keeps a stable address, its name without the version, such as <https://packages.bonk-os.app/download/SHA256SUMS>.

## License

MIT: [LICENSE](LICENSE). Logos and names of other projects belong to their owners; the use of the name and the logo of Bonk as a mark is [reserved](https://github.com/FantasmaGlad/Bonk/blob/main/docs/TRADEMARK.md).

Report a vulnerability as described in [SECURITY.md](docs/SECURITY.md). Contributions: [CONTRIBUTING.md](docs/CONTRIBUTING.md). Conduct: [CODE_OF_CONDUCT.md](docs/CODE_OF_CONDUCT.md).

## Related

| Repository | Website | Content |
| :--- | :--- | :--- |
| <img src="docs/icons/bonk.png" width="20" height="20" valign="middle" alt="Bonk">&nbsp;**[Bonk](https://github.com/FantasmaGlad/Bonk)** |  | application |
| <img src="docs/icons/bonk.png" width="20" height="20" valign="middle" alt="BonkWeb">&nbsp;**[BonkWeb](https://github.com/FantasmaGlad/BonkWeb)** | [bonk-os.app](https://bonk-os.app) | website |
| <img src="docs/icons/bonk.png" width="20" height="20" valign="middle" alt="bonk-catalog">&nbsp;**[bonk-catalog](https://github.com/FantasmaGlad/bonk-catalog)** | [catalog.bonk-os.app](https://catalog.bonk-os.app) | image catalog |
| <img src="docs/icons/linux.svg" width="20" height="20" valign="middle" alt="bonk-packages">&nbsp;**[bonk-packages](https://github.com/FantasmaGlad/bonk-packages)** | [packages.bonk-os.app](https://packages.bonk-os.app) | package repositories |
| <img src="docs/icons/homebrew.svg" width="20" height="20" valign="middle" alt="homebrew-bonk">&nbsp;**[homebrew-bonk](https://github.com/FantasmaGlad/homebrew-bonk)** | [packages.bonk-os.app](https://packages.bonk-os.app/#homebrew) | Homebrew tap |
| <img src="docs/icons/gentoo.svg" width="20" height="20" valign="middle" alt="bonk-overlay">&nbsp;**[bonk-overlay](https://github.com/FantasmaGlad/bonk-overlay)** | [packages.bonk-os.app](https://packages.bonk-os.app/#portage) | Gentoo overlay |
| <img src="docs/icons/bonk.png" width="20" height="20" valign="middle" alt="bonk-security">&nbsp;**[bonk-security](https://github.com/FantasmaGlad/bonk-security)** | [security.bonk-os.app](https://security.bonk-os.app) | security site |
| <img src="docs/icons/bonk-collaboration.png" width="20" height="20" valign="middle" alt="bonk-collaboration">&nbsp;**[bonk-collaboration](https://github.com/FantasmaGlad/bonk-collaboration)** | [docs.bonk-os.app](https://docs.bonk-os.app) | project documentation |
| <img src="docs/icons/discord.svg" width="20" height="20" valign="middle" alt="BonkDiscord">&nbsp;**[BonkDiscord](https://github.com/FantasmaGlad/BonkDiscord)** | [discord.bonk-os.app](https://discord.bonk-os.app) | Discord bot |
