# NowBar

Mac notch'i atrofida hozir qo'yilgan musiqani ko'rsatadigan Dynamic Island.
Sayt: https://nowbar-ten.vercel.app

## Ishlab chiqish

```sh
./scripts/setup.sh   # bir marta: mediaremote-adapter va Sparkle
./build.sh           # yig'adi, ~/Applications ga o'rnatadi, ishga tushiradi
./scripts/render-assets.sh   # dizayn o'zgarsa: ikonka (assets/) va sayt rasmlari (site/img) qayta chiziladi
```

Statistika: sayt Vercel Web Analytics bilan cookie'siz hisoblanadi. `/yuklab` sahifasiga kirishlar soni = yuklab olishlar.
Ilovaning o'zi hech qanday ma'lumot yubormaydi.

## Yangi versiya chiqarish

```sh
./release.sh 1.0.1
```

Yig'adi, zip qiladi, `site/appcast.xml` ni imzolaydi va push qiladi. Vercel saytni yangilaydi,
foydalanuvchilarda Sparkle yangilanishni taklif qiladi.

Yangilanishlar Keychain'dagi Sparkle EdDSA kaliti bilan imzolanadi (`nowbar` account).
Kalitni yo'qotmang: zaxira uchun `vendor/sparkle/bin/generate_keys --account nowbar -x nowbar-private.key`
va faylni xavfsiz joyda saqlang. Kalitsiz eski foydalanuvchilarga yangilanish yuborib bo'lmaydi.

## Tuzilma

- `main.swift` - butun ilova (SwiftUI + AppKit)
- `site/` - Vercel sayti, `appcast.xml`, yuklab olinadigan zip
- `vendor/` - `scripts/setup.sh` yaratadi, git'da yo'q

## Litsenziyalar

- [mediaremote-adapter](https://github.com/ungive/mediaremote-adapter) - BSD-3-Clause
- [Sparkle](https://sparkle-project.org) - MIT
