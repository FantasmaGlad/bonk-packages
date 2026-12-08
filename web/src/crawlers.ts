import { SITE } from "./links";

// Download redirects are counted per request: crawlers stay out of them.
export const robots = `User-agent: *\nDisallow: /dl/\n\nSitemap: ${SITE}/sitemap.xml\n`;

export const sitemap = (urls: string[]): string =>
  [
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">',
    ...urls.map((url) => `  <url><loc>${url}</loc></url>`),
    "</urlset>",
    "",
  ].join("\n");
