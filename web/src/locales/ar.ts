// SPDX-License-Identifier: MIT
// SPDX-FileCopyrightText: 2026 FantasmaGlad
import type { Text } from "./text";

export const AR: Text = {
  lang: "ar",
  copy: ["نسخ", "تم النسخ"],
  title: "حزم Bonk",
  description:
    "مستودعات APT وDNF وZypper وpacman وpkg في FreeBSD الموقعة لـ Bonk، وأوامر Portage وHomebrew، وملفات Scoop، ومستودع Termux موقّع، وسكربتات التثبيت.",
  lead: "مستودعات حزم موقعة لـ Bonk.",
  key: "مفتاح التوقيع:",
  fingerprint: "البصمة:",
  pkgKey: "مفتاح pkg في FreeBSD:",
  notes: {
    pacman: "معمارية x86 على Arch Linux 32.",
    freebsd: "بصلاحية root. معمارية x86 على FreeBSD 14 فقط.",
    portage:
      "يحتاج إلى eselect من الحزمة app-eselect/eselect-repository. تتطلب معمارية x86 دعم SSE2. الحزم مُعلَّمة للاختبار: يقترح الخيار --autounmask تغيير الكلمة المفتاحية، ويقبله dispatch-conf، ثم يثبت الأمر نفسه الحزمة.",
    homebrew: "أجهزة Mac من نوع Intel: من macOS 12 حتى 26.",
    termux: "دون root، عبر سطر الأوامر فقط، مع تطبيق Termux:API.",
  },
  steps: { install: "تثبيت", update: "تحديث", remove: "إلغاء التثبيت" },
  scriptsTitle: "سكربتات التثبيت",
  scripts:
    "دون نافذة أو مدير حزم، على Linux أو macOS أو Windows. على Termux، يضيف السكربت الأول مستودع APT الموقّع من Bonk الخاص بـ Termux ويثبّت bonk عبر pkg. على FreeBSD، وبصلاحية root، يهيّئ السكربت الأول، الذي يُقرأ عبر fetch -o - بدلًا من curl -fsSL، مستودع pkg الموقّع ويثبّت منه bonk. وفي البيئات الأخرى يحتاج التحقق من الإصدار المنشور إلى واحد من gpg أو gh بعد تسجيل الدخول (gh auth login) أو cosign (ومعه jq لملف install.sh)، ويتوقف السكربت إن لم يتوفر أي منها؛ ويؤدي ضبط BONK_INSECURE=1 للصدفة التي تشغّل السكربت إلى التثبيت دون هذا التحقق:",
  scriptsRemove:
    "لإلغاء التثبيت، احذف أيضًا سطر PATH الذي أضافه install.sh إلى ~/.zshrc أو ~/.bashrc أو ~/.bash_profile أو ~/.profile، أو احذف %LOCALAPPDATA%\\Programs\\Bonk من Path المستخدم في حالة install.ps1. على Termux وFreeBSD، حدّث وألغِ التثبيت بالأوامر الواردة في قسم كل منهما.",
  cli: "لاستخدام النسخة التي تعمل بسطر الأوامر فقط، استبدل bonk بـ bonk-cli، أو bonk-bin بـ bonk-cli-bin في Portage. كلاهما يثبّت الأمر bonk: تستبدل حزم APT وZypper وpacman وpkg في FreeBSD إحداهما بالأخرى، وتستبدلها DNF باستخدام --allowerasing؛ وفي Portage وHomebrew وScoop، أزل الأخرى أولًا.",
  version: "الإصدار المنشور",
  links: [
    ["https://docs.bonk-os.app", "التوثيق"],
    ["https://catalog.bonk-os.app", "الكتالوج"],
    ["https://discord.bonk-os.app", "بوت Discord"],
    ["https://bonk-os.app/ar/install/", "التثبيت"],
    ["https://security.bonk-os.app/ar/", "الأمان"],
  ],
};
