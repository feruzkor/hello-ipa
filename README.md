# HelloApp — bepul GitHub Actions bilan imzosiz `.ipa`

Bu loyiha iPhone uchun kichik SwiftUI ilova. Mac kompyuter kerak emas.
GitHub'ning bepul macOS runner'i kodni yig'adi va imzosiz `.ipa` fayl beradi.

## Natijani olish

1. **Actions → Build IPA → Run workflow** bosing. Kod o'zgarganda ish o'zi ham boshlanadi.
2. Ish tugagach, ish sahifasining pastidan `HelloApp-unsigned-ipa` artefaktini yuklab oling.
3. Ichida `HelloApp-unsigned.ipa` bor. Uni Sideloadly bilan imzolab, telefonga o'rnatasiz.

## O'zingizda build qilish uchun

```bash
brew install xcodegen
xcodegen generate
```

`HelloApp.xcodeproj` repo'da yo'q. Uni `xcodegen generate` yasaydi, shuning uchun konflikt bo'lmaydi.

## Kodni o'zgartirish

- Ekranlar: `HelloApp/ContentView.swift`
- Ilova nomi va bundle ID: `project.yml`
- Build qadamlar: `.github/workflows/build-ipa.yml`

## Bepul Apple ID chegarasi (imzolashda)

- ilova 7 kundan keyin ochilmaydi, qayta imzolash kerak;
- bir vaqtda ko'pi bilan 3 ta ilova;
- Apple ID'ga 2 faktorli himoya kerak.
