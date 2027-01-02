// SPDX-License-Identifier: MIT
// SPDX-FileCopyrightText: 2026 FantasmaGlad
import type { Text } from "./text";

export const HI: Text = {
  lang: "hi",
  copy: ["कॉपी करें", "कॉपी हो गया"],
  title: "Bonk पैकेज",
  description:
    "Bonk के लिए हस्ताक्षरित APT, DNF, Zypper, pacman और FreeBSD pkg रिपॉज़िटरी, Portage और Homebrew कमांड, Scoop मैनिफ़ेस्ट, हस्ताक्षरित Termux रिपॉज़िटरी और इंस्टॉल स्क्रिप्ट।",
  lead: "Bonk के लिए हस्ताक्षरित पैकेज रिपॉज़िटरी।",
  key: "हस्ताक्षर कुंजी:",
  fingerprint: "फ़िंगरप्रिंट:",
  pkgKey: "FreeBSD pkg कुंजी:",
  notes: {
    pacman: "Arch Linux 32 पर x86।",
    freebsd: "root के रूप में। केवल FreeBSD 14 पर x86।",
    portage:
      "app-eselect/eselect-repository से eselect की आवश्यकता है। x86 के लिए SSE2 ज़रूरी है। पैकेज परीक्षण के लिए कीवर्ड किए गए हैं: --autounmask कीवर्ड बदलने का सुझाव देता है, dispatch-conf उसे स्वीकार करता है, फिर वही कमांड इंस्टॉल करता है।",
    homebrew: "Intel Mac: macOS 12 से 26।",
    termux: "बिना root के, केवल कमांड लाइन पर, Termux:API ऐप के साथ।",
  },
  steps: { install: "इंस्टॉल करें", update: "अपडेट करें", remove: "अनइंस्टॉल करें" },
  scriptsTitle: "इंस्टॉल स्क्रिप्ट",
  scripts:
    "बिना विंडो या पैकेज मैनेजर के, Linux, macOS या Windows पर। Termux पर पहली स्क्रिप्ट Termux के लिए Bonk की हस्ताक्षरित APT रिपॉज़िटरी जोड़ती है और pkg से bonk इंस्टॉल करती है। FreeBSD पर root के रूप में पहली स्क्रिप्ट, जिसे curl -fsSL के बजाय fetch -o - से पढ़ा जाता है, हस्ताक्षरित pkg रिपॉज़िटरी सेट करती है और उससे bonk इंस्टॉल करती है। अन्य जगहों पर प्रकाशित संस्करण की प्रमाणिकता जाँचने के लिए gpg, साइन-इन किया हुआ gh (gh auth login) या cosign (install.sh के लिए jq के साथ) में से एक चाहिए, और इनमें से कोई भी न होने पर स्क्रिप्ट रुक जाती है; स्क्रिप्ट चलाने वाले shell के लिए BONK_INSECURE=1 सेट करने पर यह जाँच छोड़कर इंस्टॉल होता है:",
  scriptsRemove:
    "अनइंस्टॉल करने के लिए, install.sh द्वारा ~/.zshrc, ~/.bashrc, ~/.bash_profile या ~/.profile में जोड़ी गई PATH वाली पंक्ति भी हटाएँ, या install.ps1 के लिए %LOCALAPPDATA%\\Programs\\Bonk को उपयोगकर्ता के Path से हटाएँ। Termux और FreeBSD पर अपडेट और अनइंस्टॉल उनके खंड की कमांड से करें।",
  cli: "केवल कमांड लाइन वाले संस्करण के लिए bonk को bonk-cli से बदलें, या Portage पर bonk-bin को bonk-cli-bin से। दोनों bonk कमांड इंस्टॉल करते हैं: APT, Zypper, pacman और FreeBSD pkg में एक दूसरे की जगह लेते हैं, DNF में --allowerasing के साथ; Portage, Homebrew और Scoop में पहले दूसरा हटाएँ।",
  version: "प्रकाशित संस्करण",
  links: [
    ["https://docs.bonk-os.app", "दस्तावेज़ीकरण"],
    ["https://catalog.bonk-os.app", "कैटलॉग"],
    ["https://discord.bonk-os.app", "Discord बॉट"],
    ["https://bonk-os.app/hi/install/", "इंस्टॉल"],
    ["https://security.bonk-os.app/hi/", "सुरक्षा"],
  ],
};
