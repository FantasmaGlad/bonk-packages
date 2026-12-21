import type { ChannelId, Step } from "../channels";

export type Text = {
  lang: "en" | "fr";
  copy: [string, string];
  path: string;
  title: string;
  description: string;
  lead: string;
  key: string;
  fingerprint: string;
  pkgKey: string;
  notes: Partial<Record<ChannelId, string>>;
  steps: Record<Step, string>;
  scriptsTitle: string;
  scripts: string;
  scriptsRemove: string;
  cli: string;
  version: string;
  links: [string, string][];
  other: { href: string; lang: string; label: string };
};
