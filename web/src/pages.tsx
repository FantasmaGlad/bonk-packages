// SPDX-License-Identifier: MIT
// SPDX-FileCopyrightText: 2026 FantasmaGlad
import { CHANNELS, type Channel, SCRIPTS, SECTIONS, STEPS, type Steps } from "./channels";
import { Alternates, LanguageLinks, Preview, Structured } from "./head";
import { LANGUAGES, type Language, type LanguageEntry, pathOf, urlOf } from "./languages";
import { SPACED } from "./links";
import { AR } from "./locales/ar";
import { EN } from "./locales/en";
import { ES } from "./locales/es";
import { FR } from "./locales/fr";
import { HI } from "./locales/hi";
import type { Text } from "./locales/text";
import { ZH } from "./locales/zh";
import { Prose } from "./prose";

export const TEXTS: Record<Language, Text> = { en: EN, fr: FR, es: ES, zh: ZH, hi: HI, ar: AR };

function Head({ language, text }: { language: LanguageEntry; text: Text }) {
  return (
    <head>
      <meta charSet="utf-8" />
      <meta name="viewport" content="width=device-width, initial-scale=1" />
      <title>{text.title}</title>
      <meta name="description" content={text.description} />
      <link rel="canonical" href={urlOf(language.code)} />
      <Alternates />
      <Preview language={language} text={text} />
      <link rel="icon" href="/logo.png" />
      <link rel="stylesheet" href="/site.css" />
      <link rel="stylesheet" href="/copy.css" />
      <script src="/copy.js" defer />
      <Structured language={language} text={text} />
    </head>
  );
}

function Intro({ text }: { text: Text }) {
  return (
    <header>
      <h1>{text.title}</h1>
      <p className="lead">
        {text.lead} <Prose text={text.cli} />
      </p>
      <p className="key" id={SECTIONS.keys}>
        {text.key} <a href="/bonk.asc">bonk.asc</a> · <a href="/bonk.gpg">bonk.gpg</a> ·{" "}
        {text.fingerprint} <code>{SPACED}</code> · {text.pkgKey}{" "}
        <a href="/bonk-pkg.pub">bonk-pkg.pub</a>
      </p>
    </header>
  );
}

function Commands({ commands }: { commands: string }) {
  return (
    <pre>
      <code>{commands}</code>
    </pre>
  );
}

function StepList({ steps, text }: { steps: Steps; text: Text }) {
  return (
    <dl className="steps">
      {STEPS.map((step) => (
        <div key={step}>
          <dt>{text.steps[step]}</dt>
          <dd>
            <Commands commands={steps[step]} />
          </dd>
        </div>
      ))}
    </dl>
  );
}

function ChannelSection({ channel, text }: { channel: Channel; text: Text }) {
  const note = text.notes[channel.id];
  return (
    <section id={channel.id}>
      <h2>
        {channel.systems} ({channel.name}){" "}
        <span className="arch">· {channel.architectures.join(", ")}</span>
      </h2>
      {note && (
        <p>
          <Prose text={note} />
        </p>
      )}
      <StepList steps={channel} text={text} />
    </section>
  );
}

function Scripts({ text }: { text: Text }) {
  return (
    <section id={SECTIONS.scripts}>
      <h2>{text.scriptsTitle}</h2>
      <p>
        <Prose text={text.scripts} />
      </p>
      {SCRIPTS.map((steps) => (
        <StepList key={steps.install} steps={steps} text={text} />
      ))}
      <p>
        <Prose text={text.scriptsRemove} />
      </p>
    </section>
  );
}

function Footer({ language, text }: { language: LanguageEntry; text: Text }) {
  return (
    <footer>
      <p>
        <a href="/version.txt">{text.version}</a> · <a href="https://bonk-os.app">bonk-os.app</a> ·{" "}
        {text.links.map(([href, label]) => (
          <span key={href}>
            <a href={href}>{label}</a> ·{" "}
          </span>
        ))}
        <a href="https://github.com/FantasmaGlad/bonk-packages">GitHub</a>
        <LanguageLinks current={language} />
      </p>
    </footer>
  );
}

function Page({ language, text }: { language: LanguageEntry; text: Text }) {
  return (
    <html lang={language.tag} dir={language.dir}>
      <Head language={language} text={text} />
      <body data-copy={text.copy[0]} data-copied={text.copy[1]}>
        <main>
          <Intro text={text} />
          {CHANNELS.map((channel) => (
            <ChannelSection key={channel.id} channel={channel} text={text} />
          ))}
          <Scripts text={text} />
        </main>
        <Footer language={language} text={text} />
      </body>
    </html>
  );
}

export const PAGES = LANGUAGES.map((language) => ({
  path: `${pathOf(language.code).slice(1)}index.html`,
  url: urlOf(language.code),
  page: <Page language={language} text={TEXTS[language.code]} />,
}));
