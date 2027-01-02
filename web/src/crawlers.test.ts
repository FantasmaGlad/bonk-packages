// SPDX-License-Identifier: MIT
// SPDX-FileCopyrightText: 2026 FantasmaGlad
import { expect, it } from "vitest";
import { robots, sitemap } from "./crawlers";
import { PAGES } from "./pages";

it("lists every language and keeps crawlers off the counted download redirects", () => {
  const xml = sitemap(PAGES.map(({ url }) => url));
  expect(xml).toContain("<loc>https://packages.bonk-os.app/</loc>");
  expect(xml).toContain("<loc>https://packages.bonk-os.app/fr/</loc>");
  expect(robots).toContain("Disallow: /dl/\n");
  expect(robots).toContain("Disallow: /download/\n");
  expect(robots).toContain("Sitemap: https://packages.bonk-os.app/sitemap.xml\n");
});
