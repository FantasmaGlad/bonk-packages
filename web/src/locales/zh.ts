// SPDX-License-Identifier: MIT
// SPDX-FileCopyrightText: 2026 FantasmaGlad
import type { Text } from "./text";

export const ZH: Text = {
  lang: "zh",
  copy: ["复制", "已复制"],
  title: "Bonk 软件包",
  description:
    "为 Bonk 提供的已签名 APT、DNF、Zypper、pacman 和 FreeBSD pkg 软件仓库，Portage 与 Homebrew 命令，Scoop 清单，已签名的 Termux 仓库以及安装脚本。",
  lead: "Bonk 的已签名软件包仓库。",
  key: "签名密钥：",
  fingerprint: "指纹：",
  pkgKey: "FreeBSD pkg 密钥：",
  notes: {
    pacman: "x86，适用于 Arch Linux 32。",
    freebsd: "以 root 身份运行。x86 仅支持 FreeBSD 14。",
    portage:
      "需要 app-eselect/eselect-repository 提供的 eselect。x86 需要 SSE2。这些软件包处于测试关键字状态：--autounmask 会提议更改关键字，dispatch-conf 接受后，同一命令即可安装。",
    homebrew: "Intel Mac：macOS 12 至 26。",
    termux: "无需 root，仅命令行，并需要 Termux:API 应用。",
  },
  steps: { install: "安装", update: "更新", remove: "卸载" },
  scriptsTitle: "安装脚本",
  scripts:
    "无需窗口或软件包管理器，适用于 Linux、macOS 或 Windows。在 Termux 上，第一个脚本会添加 Bonk 面向 Termux 的已签名 APT 仓库，并通过 pkg 安装 bonk。在 FreeBSD 上，以 root 身份运行第一个脚本（使用 fetch -o - 代替 curl -fsSL 读取），即可配置已签名的 pkg 仓库并从中安装 bonk。在其他系统上，需要 gpg、已登录的 gh（gh auth login）或 cosign（install.sh 还需 jq）之一来验证发布的版本，若三者都不具备，脚本将停止运行；为运行脚本的 shell 设置 BONK_INSECURE=1 可跳过此检查并安装：",
  scriptsRemove:
    "卸载时，还需删除 install.sh 添加到 ~/.zshrc、~/.bashrc、~/.bash_profile 或 ~/.profile 中的 PATH 行；对于 install.ps1，则需将 %LOCALAPPDATA%\\Programs\\Bonk 从用户的 Path 中移除。在 Termux 和 FreeBSD 上，请使用各自章节中的命令进行更新和卸载。",
  cli: "若只需要命令行版本，请将 bonk 替换为 bonk-cli；在 Portage 上则将 bonk-bin 替换为 bonk-cli-bin。两者都会安装 bonk 命令：APT、Zypper、pacman 和 FreeBSD pkg 中二者可互相替换，DNF 需使用 --allowerasing；在 Portage、Homebrew 和 Scoop 中，请先移除另一个。",
  version: "已发布版本",
  links: [
    ["https://docs.bonk-os.app", "文档"],
    ["https://catalog.bonk-os.app", "目录"],
    ["https://discord.bonk-os.app", "Discord 机器人"],
    ["https://bonk-os.app/zh/install/", "安装"],
    ["https://security.bonk-os.app/zh/", "安全"],
  ],
};
