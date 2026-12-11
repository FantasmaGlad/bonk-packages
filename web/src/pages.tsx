import { SITE, SPACED } from "./links";
import { EN } from "./locales/en";
import { FR } from "./locales/fr";
import type { Text } from "./locales/text";
import { MANAGERS } from "./managers";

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
      <p className="key">
        {text.key} <a href="/bonk.asc">bonk.asc</a> · <a href="/bonk.gpg">bonk.gpg</a> ·{" "}
        {text.fingerprint} <code>{SPACED}</code> · FreeBSD pkg:{" "}
        <a href="/bonk-pkg.pub">bonk-pkg.pub</a>
      </p>
    </header>
  );
}

function Others({ text }: { text: Text }) {
  return (
    <section>
      <h2>{text.others}</h2>
      <pre>
        <code>brew install fantasmaglad/bonk/bonk</code>
      </pre>
      <pre>
        <code>{`scoop install ${SITE}/scoop/bonk.json`}</code>
      </pre>
      <p>{text.scripts}</p>
      <pre>
        <code>{`curl -fsSL ${SITE}/install.sh | sh`}</code>
      </pre>
      <pre>
        <code>{`irm ${SITE}/install.ps1 | iex`}</code>
      </pre>
    </section>
  );
}

function Footer({ text }: { text: Text }) {
  return (
    <footer>
      <p>
        <a href="https://bonk-os.app">bonk-os.app</a> ·{" "}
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
          {MANAGERS.map(([name, commands]) => (
            <section key={name}>
              <h2>{name}</h2>
              <pre>
                <code>{commands}</code>
              </pre>
            </section>
          ))}
          <Others text={text} />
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
