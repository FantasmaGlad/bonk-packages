// SPDX-License-Identifier: MIT
// SPDX-FileCopyrightText: 2026 FantasmaGlad
import { LANGUAGES, type LanguageEntry, pathOf, urlOf } from "./languages";
import { SITE } from "./links";

type Summary = { title: string; description: string };

export function Alternates() {
  return (
    <>
      {LANGUAGES.map(({ code, tag }) => (
        <link key={code} rel="alternate" hrefLang={tag} href={urlOf(code)} />
      ))}
      <link rel="alternate" hrefLang="x-default" href={urlOf("en")} />
    </>
  );
}

export function Preview({ language, text }: { language: LanguageEntry; text: Summary }) {
  return (
    <>
      <meta property="og:type" content="website" />
      <meta property="og:site_name" content="Bonk" />
      <meta property="og:title" content={text.title} />
      <meta property="og:description" content={text.description} />
      <meta property="og:url" content={urlOf(language.code)} />
      <meta property="og:locale" content={language.locale} />
      {LANGUAGES.filter(({ code }) => code !== language.code).map(({ code, locale }) => (
        <meta key={code} property="og:locale:alternate" content={locale} />
      ))}
      <meta property="og:image" content={`${SITE}/share/${language.code}.png`} />
      <meta property="og:image:type" content="image/png" />
      <meta property="og:image:width" content="1280" />
      <meta property="og:image:height" content="640" />
      <meta property="og:image:alt" content={text.title} />
      <meta name="twitter:card" content="summary_large_image" />
    </>
  );
}

export function Structured({ language, text }: { language: LanguageEntry; text: Summary }) {
  const data = {
    "@context": "https://schema.org",
    "@type": "WebSite",
    name: text.title,
    alternateName: new URL(SITE).host,
    url: urlOf(language.code),
    inLanguage: language.tag,
  };
  return (
    <script
      type="application/ld+json"
      // biome-ignore lint/security/noDangerouslySetInnerHtml: JSON of constants, with < escaped.
      dangerouslySetInnerHTML={{ __html: JSON.stringify(data).replace(/</g, "\\u003c") }}
    />
  );
}

export function LanguageLinks({ current }: { current: LanguageEntry }) {
  return LANGUAGES.filter(({ code }) => code !== current.code).map(({ code, tag, name }) => (
    <span key={code}>
      {" "}
      ·{" "}
      <a href={pathOf(code)} lang={tag} hrefLang={tag}>
        {name}
      </a>
    </span>
  ));
}
