// SPDX-License-Identifier: MIT
// SPDX-FileCopyrightText: 2026 FantasmaGlad
import type { ChannelId, Step } from "../channels";
import type { Language } from "../languages";

export type Text = {
  lang: Language;
  copy: [string, string];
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
};
