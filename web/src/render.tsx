// SPDX-License-Identifier: MIT
// SPDX-FileCopyrightText: 2026 FantasmaGlad
import { cpSync, mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { renderToStaticMarkup } from "react-dom/server";
import { robots, sitemap } from "./crawlers";
import { PAGES } from "./pages";

const output = "dist";
cpSync("public", output, { recursive: true });
for (const { path, page } of PAGES) {
  const target = join(output, path);
  mkdirSync(dirname(target), { recursive: true });
  writeFileSync(target, `<!doctype html>\n${renderToStaticMarkup(page)}\n`);
}
writeFileSync(join(output, "robots.txt"), robots);
writeFileSync(join(output, "sitemap.xml"), sitemap(PAGES.map(({ url }) => url)));
