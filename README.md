# ETH Wallet — Flutter ilovasi (iOS + Android)

Binafsha neon uslubidagi ETH hamyon ilovasi. Barcha matnlar **o'zbek tilida**.

## Ekranlar / funksiyalar
- **Ro'yxatdan o'tish**: Ism, Familiya, Telefon, Pasport ID (seriya + raqam), PIN-kod
- **Asosiy**: logotip (tanga) — ustiga bosganda balansga **+0.0001 ETH** qo'shiladi, balans ≈$ hisoblanadi
- **Profil**: ism/familiya/telefon/pasport, avatar rasm tanlash, kartalar, tranzaksiyalar
- **Mening kartalarim**: standart karta yo'q — faqat **o'zingiz qo'shgan VISA kartalar**; bir nechta karta qo'shish va tanlash
- **Pul yechish**: VISA karta + summa. **Yechib olish**ni bosganda avval **kirish kodi (7275)** so'raladi, keyin pul yechish bo'limi ochiladi
- **PIN tasdiqlash**: summani kiritib "Davom etish" bosilganda ro'yxatdan o'tishda qo'ygan 4 xonali PIN so'raladi
- **Tranzaksiyalar tarixi**: har bir pul yechish yozib boriladi
- Ma'lumotlar telefon xotirasida saqlanadi (`shared_preferences`)

> **Kirish kodi (pul yechish bo'limiga): `7275`**

---

## GitHub'ga joylash

```bash
# loyiha papkasida:
git init
git add .
git commit -m "ETH Wallet Flutter app"
git branch -M main

# GitHub'da yangi (bo'sh) repo oching, so'ng:
git remote add origin https://github.com/FOYDALANUVCHI/eth-wallet.git
git push -u origin main
```

`FOYDALANUVCHI` — o'zingizning GitHub username'ingiz.

---

## iOS .ipa faylni olish (Mac shart emas)

`push` qilganingizdan so'ng GitHub avtomatik build qiladi:

1. GitHub'da repo → **Actions** bo'limi
2. **"iOS Build (IPA)"** workflow ishga tushadi (macOS serverda)
3. Tugagach, workflow sahifasida pastda **Artifacts → `ETHWallet-ipa`** — yuklab oling (ichida `ETHWallet.ipa`)

> Bu **imzosiz (unsigned)** IPA. iPhone'ga o'rnatish uchun quyidagilardan biri:
> - **Sideloadly** yoki **AltStore** (Windows/Mac) — o'z Apple ID'ingiz bilan imzolab o'rnatadi (7 kunlik bepul sertifikat)
> - Yoki **pullik Apple Developer akkaunt** ($99/yil) bilan to'g'ridan-to'g'ri imzolab, TestFlight/App Store'ga chiqarish

## Mahalliy ishga tushirish (Mac/kompyuterda Flutter bor bo'lsa)
```bash
flutter create --platforms=ios,android .
flutter pub get
flutter run        # ulangan telefon yoki emulatorda
```

## Android APK (ixtiyoriy)
```bash
flutter build apk --release
# build/app/outputs/flutter-apk/app-release.apk
```
