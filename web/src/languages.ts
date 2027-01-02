// SPDX-License-Identifier: MIT
// SPDX-FileCopyrightText: 2026 FantasmaGlad
import { SITE } from "./links";

export const LANGUAGES = [
  { code: "en", tag: "en", locale: "en_US", name: "English", dir: "ltr" },
  { code: "fr", tag: "fr", locale: "fr_FR", name: "Français", dir: "ltr" },
  { code: "es", tag: "es", locale: "es_ES", name: "Español", dir: "ltr" },
  { code: "zh", tag: "zh-Hans", locale: "zh_CN", name: "简体中文", dir: "ltr" },
  { code: "hi", tag: "hi", locale: "hi_IN", name: "हिन्दी", dir: "ltr" },
  { code: "ar", tag: "ar", locale: "ar_AR", name: "العربية", dir: "rtl" },
] as const;

export type LanguageEntry = (typeof LANGUAGES)[number];
export type Language = LanguageEntry["code"];

export const pathOf = (code: Language): string => (code === "en" ? "/" : `/${code}/`);

export const urlOf = (code: Language): string => `${SITE}${pathOf(code)}`;
