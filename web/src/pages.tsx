import { CHANNELS, type Channel, SCRIPTS, SECTIONS, STEPS, type Steps } from "./channels";
import { SITE, SPACED } from "./links";
import { EN } from "./locales/en";
import { FR } from "./locales/fr";
import type { Text } from "./locales/text";

const urlOf = (text: Text): string => `${SITE}${text.path}`;

function Head({ text }: { text: Text }) {
  return (
    <head>
      <meta charSet="utf-8" />
      <meta name="viewport" content="width=device-width, initial-scale=1" />
      <title>{text.title}</title>
      <meta name="description" content={text.description} />
      <link rel="canonical" href={urlOf(text)} />
      <link rel="alternate" hrefLang="en" href={`${SITE}/`} />
      <link rel="alternate" hrefLang="fr" href={`${SITE}/fr/`} />
      <link rel="icon" href="/logo.png" />
      <link rel="stylesheet" href="/site.css" />
      <link rel="stylesheet" href="/copy.css" />
      <script src="/copy.js" defer />
    </head>
  );
}

function Intro({ text }: { text: Text }) {
  return (
    <header>
      <h1>{text.title}</h1>
      <p className="lead">
        {text.lead} {text.cli}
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
      {note && <p>{note}</p>}
      <StepList steps={channel} text={text} />
    </section>
  );
}

function Scripts({ text }: { text: Text }) {
  return (
    <section id={SECTIONS.scripts}>
      <h2>{text.scriptsTitle}</h2>
      <p>{text.scripts}</p>
      {SCRIPTS.map((steps) => (
        <StepList key={steps.install} steps={steps} text={text} />
      ))}
      <p>{text.scriptsRemove}</p>
    </section>
  );
}

function Footer({ text }: { text: Text }) {
  return (
    <footer>
      <p>
        <a href="/version.txt">{text.version}</a> · <a href="https://bonk-os.app">bonk-os.app</a> ·{" "}
        {text.links.map(([href, label]) => (
          <span key={href}>
            <a href={href}>{label}</a> ·{" "}
          </span>
        ))}
        <a href="https://github.com/FantasmaGlad/bonk-packages">GitHub</a> ·{" "}
        <a href={text.other.href} lang={text.other.lang} hrefLang={text.other.lang}>
          {text.other.label}
        </a>
      </p>
    </footer>
  );
}

function Page({ text }: { text: Text }) {
  return (
    <html lang={text.lang}>
      <Head text={text} />
      <body data-copy={text.copy[0]} data-copied={text.copy[1]}>
        <main>
          <Intro text={text} />
          {CHANNELS.map((channel) => (
            <ChannelSection key={channel.id} channel={channel} text={text} />
          ))}
          <Scripts text={text} />
        </main>
        <Footer text={text} />
      </body>
    </html>
  );
}

export const PAGES = [EN, FR].map((text) => ({
  path: `${text.path.slice(1)}index.html`,
  url: urlOf(text),
  page: <Page text={text} />,
}));
