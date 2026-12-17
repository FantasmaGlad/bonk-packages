import { renderToStaticMarkup } from "react-dom/server";
import { expect, it } from "vitest";
import { ANCHORS, CHANNELS } from "./channels";
import { EN } from "./locales/en";
import { PAGES } from "./pages";

const html = PAGES.map(({ page }) => renderToStaticMarkup(page));

const ENTITIES: Record<string, string> = {
  "&amp;": "&",
  "&lt;": "<",
  "&gt;": ">",
  "&quot;": '"',
  "&#x27;": "'",
};

const decode = (markup: string): string =>
  markup.replace(
    new RegExp(Object.keys(ENTITIES).join("|"), "g"),
    (entity) => ENTITIES[entity] ?? entity,
  );

const section = (page: string, id: string): string =>
  page.match(new RegExp(`<section id="${id}">([\\s\\S]*?)</section>`))?.[1] ?? "";

const commandsOf = (markup: string): string[] =>
  [...markup.matchAll(/<code>([\s\S]*?)<\/code>/g)].map(([, code = ""]) => decode(code));

it("gives both languages, the key fingerprint and the commands of each package manager", () => {
  expect(PAGES.map(({ path }) => path)).toEqual(["index.html", "fr/index.html"]);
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
    expect(page).toContain("pkg install termux-api");
    expect(page).toContain("/install.sh | sh");
    expect(page).toContain("/install.ps1 | iex");
  }
  expect(html[1]).toContain('lang="fr"');
});

it("gives each channel, the keys and the scripts one stable anchor, the same in both languages", () => {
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
    for (const { id, name, commands } of CHANNELS) {
      const markup = section(page, id);
      expect(markup).toContain(`(${name})`);
      expect(commandsOf(markup)).toEqual([commands]);
    }
  }
});

it("gives the expected Portage and Homebrew commands and systems", () => {
  for (const page of html) {
    expect(commandsOf(section(page, "portage"))).toEqual([
      [
        "sudo eselect repository add bonk git https://github.com/FantasmaGlad/bonk-overlay.git",
        "sudo emaint sync --repo bonk",
        "sudo emerge --autounmask sys-apps/bonk-bin",
      ].join("\n"),
    ]);
    expect(commandsOf(section(page, "homebrew"))).toEqual(["brew install fantasmaglad/bonk/bonk"]);
    expect(section(page, "homebrew")).toContain("macOS 12+, Linux (Homebrew)");
    expect(section(page, "freebsd")).toMatch(/FreeBSD 14/);
    expect(section(page, "portage")).toContain("app-eselect/eselect-repository");
    expect(section(page, "homebrew")).toContain("macOS 12");
    expect(section(page, "homebrew")).toContain("26");
    expect(section(page, "scripts")).toMatch(/APT/);
  }
});

it("says that DNF replaces one product with the other only with --allowerasing", () => {
  for (const page of html) {
    expect(decode(page)).toMatch(/DNF (with|avec) --allowerasing/);
  }
});

it("announces no channel that is not published", () => {
  for (const page of html) {
    expect(page).not.toMatch(/\b(aur|winget|yay|paru)\b/i);
  }
});

it("shows no English label on the French page", () => {
  const french = html[1] ?? "";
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
    expect(french).not.toContain(label);
  }
  expect(french).not.toMatch(/FreeBSD pkg:|, root\b/);
});

it("keeps styles out of the page and loads only the copy button", () => {
  for (const page of html) {
    expect(page).toContain('href="/site.css"');
    expect(page).toContain('href="/copy.css"');
    expect(page).not.toContain("<style");
    expect(page.match(/<script[^>]*>/g)).toEqual(['<script src="/copy.js" defer="">']);
  }
});
