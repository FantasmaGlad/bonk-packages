// SPDX-License-Identifier: MIT
// SPDX-FileCopyrightText: 2026 FantasmaGlad
import { existsSync } from "node:fs";
import { renderToStaticMarkup } from "react-dom/server";
import { expect, it } from "vitest";
import { ANCHORS, CHANNELS, SCRIPTS, STEPS } from "./channels";
import { LANGUAGES } from "./languages";
import { EN } from "./locales/en";
import { PAGES, TEXTS as TEXT_BY_CODE } from "./pages";

const TEXTS = LANGUAGES.map(({ code }) => TEXT_BY_CODE[code]);

const html = PAGES.map(({ page }) => renderToStaticMarkup(page));

const ENTITIES: Record<string, string> = {
  "&amp;": "&",
  "&lt;": "<",
  "&gt;": ">",
  "&quot;": '"',
  "&#x27;": "'",
};

const decode = (markup: string): string =>
  markup
    .replace(/<\/?bdi[^>]*>/g, "")
    .replace(
      new RegExp(Object.keys(ENTITIES).join("|"), "g"),
      (entity) => ENTITIES[entity] ?? entity,
    );

const section = (page: string, id: string): string =>
  page.match(new RegExp(`<section id="${id}">([\\s\\S]*?)</section>`))?.[1] ?? "";

const commandsOf = (markup: string): string[] =>
  [...markup.matchAll(/<code>([\s\S]*?)<\/code>/g)].map(([, code = ""]) => decode(code));

it("gives every language, the key fingerprint and the commands of each package manager", () => {
  expect(PAGES.map(({ path }) => path)).toEqual(
    LANGUAGES.map(({ code }) => (code === "en" ? "index.html" : `${code}/index.html`)),
  );
  for (const page of html) {
    expect(page).toContain("8DE6 80FF BE47 5B66 3E8B 019A 7578 66E3 4D67 014B");
    expect(page).toContain("sudo apt install bonk");
    expect(page).toContain("sudo dnf install bonk");
    expect(page).toContain("sudo zypper install bonk");
    expect(page).toContain("sudo pacman -Syu bonk");
    expect(page).toContain("/freebsd/$(uname -p)");
    expect(page).toContain('href="/bonk-pkg.pub"');
    expect(page).toContain("sudo emerge --autounmask sys-apps/bonk-bin");
    expect(page).toContain("brew install fantasmaglad/bonk/bonk");
    expect(page).toContain("/scoop/bonk.json");
    expect(page).not.toContain("pkg install termux-api");
    expect(page).toContain("/install.sh | sh");
    expect(page).toContain("/install.ps1 | iex");
  }
  expect(html[1]).toContain('lang="fr"');
});

it("gives each channel, the keys and the scripts one stable anchor, the same in every language", () => {
  expect(ANCHORS).toEqual([
    "keys",
    "apt",
    "dnf",
    "zypper",
    "pacman",
    "freebsd",
    "portage",
    "homebrew",
    "scoop",
    "termux",
    "scripts",
  ]);
  for (const page of html) {
    expect([...page.matchAll(/\sid="([^"]+)"/g)].map(([, id]) => id)).toEqual(ANCHORS);
  }
});

it("renders each published channel in its own section with its commands", () => {
  for (const page of html) {
    for (const channel of CHANNELS) {
      const markup = section(page, channel.id);
      expect(markup).toContain(`(${channel.name})`);
      expect(commandsOf(markup)).toEqual(STEPS.map((step) => channel[step]));
    }
  }
});

it("gives every published channel and install script its install, update and uninstall commands", () => {
  for (const steps of [...CHANNELS, ...SCRIPTS]) {
    for (const step of STEPS) {
      expect(steps[step].trim()).not.toBe("");
    }
  }
  TEXTS.forEach((text, index) => {
    const page = html[index] ?? "";
    const labels = STEPS.map((step) => `<dt>${text.steps[step]}</dt>`).join("");
    for (const id of [...CHANNELS.map(({ id }) => id), "scripts"]) {
      const markup = section(page, id);
      const count = id === "scripts" ? SCRIPTS.length : 1;
      expect(markup.replace(/<dd>[\s\S]*?<\/dd>|<\/?div>/g, "")).toContain(labels);
      expect(markup.match(/<dt>/g)).toHaveLength(STEPS.length * count);
    }
    expect(commandsOf(section(page, "scripts"))).toEqual(
      SCRIPTS.flatMap((steps) => STEPS.map((step) => steps[step])),
    );
  });
});

it("updates and uninstalls each channel and script with the expected commands", () => {
  const expected = {
    apt: [
      "sudo apt update && sudo apt upgrade bonk",
      "sudo apt remove bonk\nsudo rm /etc/apt/sources.list.d/bonk.list /etc/apt/keyrings/bonk.gpg",
    ],
    dnf: [
      "sudo dnf upgrade bonk",
      "sudo dnf remove bonk\nsudo rm /etc/yum.repos.d/bonk.repo\nsudo rpm -e $(rpm -qa 'gpg-pubkey*' | grep -i 4d67014b)",
    ],
    zypper: [
      "sudo zypper update bonk",
      "sudo zypper remove bonk\nsudo zypper removerepo bonk\nsudo rpm -e $(rpm -qa 'gpg-pubkey*' | grep -i 4d67014b)",
    ],
    pacman: [
      "sudo pacman -Syu",
      "sudo pacman -R bonk\nsudo sed -i '/^\\[bonk\\]$/,/^Server *=/d' /etc/pacman.conf\nsudo pacman-key --delete 8DE680FFBE475B663E8B019A757866E34D67014B",
    ],
    freebsd: [
      "pkg upgrade bonk",
      "pkg delete bonk\nrm /usr/local/etc/pkg/repos/bonk.conf /usr/local/etc/pkg/keys/bonk.pub",
    ],
    portage: [
      "sudo emaint sync --repo bonk && sudo emerge --update sys-apps/bonk-bin",
      "sudo emerge --unmerge sys-apps/bonk-bin\nsudo eselect repository remove -f bonk",
    ],
    homebrew: ["brew upgrade bonk", "brew uninstall bonk\nbrew untap fantasmaglad/bonk"],
    scoop: [
      "scoop uninstall bonk; scoop install https://packages.bonk-os.app/scoop/bonk.json",
      "scoop uninstall bonk",
    ],
    termux: [
      "pkg upgrade",
      'pkg uninstall bonk\nrm "$PREFIX/etc/apt/sources.list.d/bonk.list" "$PREFIX/etc/apt/trusted.gpg.d/bonk.asc"',
    ],
  };
  expect(
    Object.fromEntries(CHANNELS.map(({ id, update, remove }) => [id, [update, remove]])),
  ).toEqual(expected);
  expect(SCRIPTS.map(({ install, update, remove }) => [update === install, remove])).toEqual([
    [true, "rm ~/.local/bin/bonk"],
    [true, 'Remove-Item -Recurse "$env:LOCALAPPDATA\\Programs\\Bonk"'],
  ]);
});

it("gives the expected Portage and Homebrew commands and systems", () => {
  for (const page of html) {
    expect(commandsOf(section(page, "portage"))[0]).toEqual(
      [
        "sudo eselect repository add bonk git https://github.com/FantasmaGlad/bonk-overlay.git",
        "sudo emaint sync --repo bonk",
        "sudo emerge --autounmask sys-apps/bonk-bin",
      ].join("\n"),
    );
    expect(commandsOf(section(page, "homebrew"))[0]).toEqual("brew install fantasmaglad/bonk/bonk");
    expect(section(page, "apt")).toContain("Debian, Ubuntu, Mint (APT)");
    expect(section(page, "dnf")).toContain("Fedora, RHEL, Rocky, Alma (DNF)");
    expect(section(page, "zypper")).toContain("openSUSE, SLES (Zypper)");
    expect(section(page, "pacman")).toContain("Arch, Manjaro (pacman)");
    expect(section(page, "homebrew")).toContain("macOS 12+, Linux (Homebrew)");
    expect(section(page, "freebsd")).toMatch(/FreeBSD 14/);
    expect(section(page, "portage")).toContain("app-eselect/eselect-repository");
    expect(section(page, "homebrew")).toContain("macOS 12");
    expect(section(page, "homebrew")).toContain("26");
    expect(section(page, "scripts")).toMatch(/APT/);
  }
});

it("offers 32-bit x86 only where its packages install", () => {
  for (const page of html) {
    expect(section(page, "dnf")).not.toMatch(/x86,/);
    expect(section(page, "zypper")).toMatch(/x86,/);
    expect(section(page, "pacman")).toContain("Arch Linux 32");
  }
});

it("says that the scripts stop without a tool that authenticates the release", () => {
  for (const page of html) {
    expect(section(page, "scripts")).toContain("BONK_INSECURE=1");
  }
});

it("links the published version and the other sites", () => {
  for (const page of html) {
    expect(page).toContain('href="/version.txt"');
    expect(page).toContain('href="https://docs.bonk-os.app"');
    expect(page).toContain('href="https://catalog.bonk-os.app"');
    expect(page).toContain('href="https://discord.bonk-os.app"');
  }
});

it("says that DNF replaces one product with the other only with --allowerasing", () => {
  for (const page of html) {
    expect(decode(page)).toMatch(/DNF[^.;，；،؛]*--allowerasing/);
  }
});

it("announces no channel that is not published", () => {
  for (const page of html) {
    expect(page).not.toMatch(/\b(aur|winget|yay|paru)\b/i);
  }
});

it.each(html.slice(1))("shows no English label on a translated page", (translated) => {
  const labels = [
    EN.lead,
    EN.key,
    EN.fingerprint,
    EN.pkgKey,
    EN.scriptsTitle,
    EN.scripts,
    EN.cli,
    ...Object.values(EN.notes),
  ];
  for (const label of labels) {
    expect(decode(translated)).not.toContain(label);
  }
});

it("keeps styles out of the page and loads only the copy button", () => {
  for (const page of html) {
    expect(page).toContain('href="/site.css"');
    expect(page).toContain('href="/copy.css"');
    expect(page).not.toContain("<style");
    expect(page.match(/<script[^>]*>/g)).toEqual([
      '<script src="/copy.js" defer="">',
      '<script type="application/ld+json">',
    ]);
  }
});

it("tells each page its language, its address and the same alternates", () => {
  for (const [index, { code, tag, dir }] of LANGUAGES.entries()) {
    const { page, url } = PAGES[index] ?? { page: null, url: "" };
    const markup = renderToStaticMarkup(page);
    expect(markup).toContain(`<html lang="${tag}" dir="${dir}">`);
    expect(markup).toContain(`<link rel="canonical" href="${url}"/>`);
    const alternates = [
      ...markup.matchAll(/<link rel="alternate" hrefLang="([^"]+)" href="([^"]+)"/g),
    ];
    expect(alternates.map(([, language]) => language)).toEqual([
      ...LANGUAGES.map((language) => language.tag),
      "x-default",
    ]);
    expect(alternates.map(([, , href]) => href)).toContain(url);
    expect(alternates.at(-1)?.[2]).toBe(PAGES[0]?.url);
    expect(markup).toContain(`content="${new URL(url).origin}/share/${code}.png"`);
    expect(markup).toContain(`"inLanguage":"${tag}"`);
    expect(dir).toBe(code === "ar" ? "rtl" : "ltr");
    expect(existsSync(`public/share/${code}.png`), code).toBe(true);
    expect(markup.match(/<a href="[^"]*" lang=/g)).toHaveLength(LANGUAGES.length - 1);
  }
});

it("keeps options and paths readable inside right-to-left text", () => {
  const arabic = html.at(-1) ?? "";
  for (const term of ["--allowerasing", "--autounmask", "~/.bashrc", "BONK_INSECURE=1"]) {
    expect(arabic).toContain(`<bdi dir="ltr">${term}</bdi>`);
  }
  for (const [index, { code }] of LANGUAGES.entries()) {
    expect(decode(html[index] ?? ""), code).toContain(TEXT_BY_CODE[code].cli);
  }
});

it("keeps the commands, options and paths of the English texts in every language", () => {
  const fixed = (text: string) =>
    [
      ...text.matchAll(
        /--[\w-]+|~\/[\w.]+|%\w+%\\[\w\\]*\w|fetch -o -|curl -fsSL|\bbonk(?:-\w+)*|gh auth login|\w+\.(?:sh|ps1)|BONK_INSECURE=1/g,
      ),
    ]
      .map(([part]) => part)
      .toSorted();
  for (const { code } of LANGUAGES) {
    const text = TEXT_BY_CODE[code];
    for (const field of ["cli", "scripts", "scriptsRemove"] as const) {
      expect(new Set(fixed(text[field])), `${code} ${field}`).toEqual(new Set(fixed(EN[field])));
    }
    const home = code === "en" ? "" : `${code}/`;
    expect(text.links.map(([href]) => href)).toContain(`https://bonk-os.app/${home}install/`);
  }
});
