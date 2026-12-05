export type Text = {
  lang: "en" | "fr";
  path: string;
  title: string;
  description: string;
  lead: string;
  key: string;
  fingerprint: string;
  others: string;
  scripts: string;
  cli: string;
  links: [string, string][];
  other: { href: string; lang: string; label: string };
};
