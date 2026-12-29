# آنتن‌یار (AntenHelper) 📡

اپ iOS **SwiftUI فارسی و راست‌به‌چپ** برای برگرداندن آنتن و دیباگ اینترنت آیفون **۱۶ به بعد** در ایران — ساخته‌شده و بیلدشده به‌صورت خودکار با **GitHub Actions** و خروجی **`.ipa` آنساین (unsigned)**.

> ⚠️ این اپ آنساین است و در App Store نیست. با AltStore / SideStore / Sideloadly / ESign / Scarlet روی گوشی خودت امضا و نصبش می‌کنی.

---

## ✨ قابلیت‌ها

### ۱) ۶ پروفایل تمیز `.mobileconfig` اپراتورهای ایران (داخل خود اپ)
هر ۶ فایل عیناً از مخزن عمومی [`AmyraxVPN-Main/anten`](https://github.com/AmyraxVPN-Main/anten) (iRegister 1.1، کامیت `54e5046`) گرفته شده‌اند؛ فقط کلید رسمی `com.apple.cellular` دارند و هیچ VPN/پروکسی جعلی در آن‌ها نیست.

| اپراتور | PLMN | APN | پروتکل | نکته |
|---|---|---|---|---|
| همراه اول (MCI) | `432-11` (IRN11) | `mcinet` | IPv4+IPv6، PAP | بدون `AttachAPN` |
| ایرانسل (MTN) | `432-35` (IRNMI) | `mtnirancell` | IPv4، PAP | با `AttachAPN` · باند LTE 1800/2600/3500 · **VoLTE تأییدشده (Dec 2026)** |
| رایتل (Rightel) | `432-20` (IRNTT) | `rightel` (RighTel) | IPv4+IPv6، PAP | — |
| شاتل موبایل | `432-08` | `shatelmobile` | IPv4+IPv6، PAP | Username: `shatelmobile` · IMS: `SHM-IMS` |
| سامانتل | `432-10` | `samantel` | IPv4+IPv6، PAP | — |
| آپتل (ApTel) | `432-02` | `aptel` | IPv4+IPv6، PAP | — |

- **سرور محلی `NWListener` روی `127.0.0.1` با پورت آزاد:** با زدن «نصب پروفایل»، لینک `http://127.0.0.1:<port>/anten-<carrier>.mobileconfig` با هدرهای `Content-Type: application/x-apple-aspen-config` و `Content-Disposition: attachment` در Safari باز می‌شود؛ بدون اینترنت و بدون سرور خارجی.
- راهنمای گام‌به‌گام «Allow → Settings → Profile Downloaded → Install» داخل اپ.

### ۲) مانیتور زندهٔ آنتن و اینترنت
- `NWPathMonitor`: تشخیص زندهٔ `Cellular` / `Wi-Fi` / `Offline` / `Constrained` / `Expensive`.
- `CTTelephonyNetworkInfo` (CoreTelephony): فناوری شبکهٔ رادیویی (`5G NR` / `LTE` / `3G` / …) و شناسایی سیم‌کارت از روی MCC/MNC و تطبیق با جدول زندهٔ ایران.
- **دیباگ هوشمند ایران (داخلی vs بین‌الملل)** با دکمهٔ «تست و دیباگ الان»:
  - شبکهٔ داخلی ایران: `digikala.com` و `aparat.com`
  - مسیر بین‌الملل: `captive.apple.com`، `google.com/generate_204`، `1.1.1.1`
  - DNS: `captive.apple.com`، `www.google.com`، `www.digikala.com`
  - نتیجهٔ هوشمند:
    - هر دو OK ← **«آنتن و اینترنت بین‌الملل سالم»**
    - فقط داخلی OK ← **«آنتن و شبکهٔ ملی وصل است؛ مشکل از مسیر بین‌الملل/DNS است (نیازی به دستکاری آنتن نیست)»**
    - هر دو Fail ← **«دیتا/آنتن قطع است — گام ریکاوری LTE و حالت هواپیما را بزن»**
- **تاریخچهٔ قطعی/بازیابی/تغییر شبکه و دیباگ** در `UserDefaults` + خروجی متنی و پاک‌کردن.

### ۳) مرکز ریکاوری LTE
- مسیر دقیق iOS: `Settings → Cellular → Cellular Data Options → Voice & Data → LTE`
- پاک‌کردن پروفایل‌های خراب قبلی: `Settings → General → VPN & Device Management`
- یادآوری خط اینترنت درست در آیفون دو‌سیم‌کارت: `Settings → Cellular → Cellular Data`
- دکمهٔ «باز کردن تنظیمات (Settings)» (`UIApplication.openSettingsURLString`)
- راهنمای شورتکات ۲ مرحله‌ای: `Set Airplane Mode On → Wait 7s → Off` + دکمهٔ باز کردن `shortcuts://`
- **چک‌لیست تعاملی «ریکاوری با eSIM موقت (BetterRoaming)»** (۶ مرحله با ذخیرهٔ تیک‌ها):
  1. اتصال به Wi-Fi و `Settings → Cellular → Voice & Data → LTE`
  2. خارج کردن سیم‌کارت فیزیکی ایرانی
  3. `betterroaming.com` ← `Get free eSIM` ← `Activate` ← `Data only` ← `Not now`
  4. صبر تا ثبت/شناسایی eSIM روی گوشی
  5. برگرداندن سیم‌کارت ایرانی و صبر برای آنتن/LTE/تماس/پیامک
  6. حذف eSIM موقت: `Settings → Cellular → BetterRoaming → Delete eSIM`
  - نکتهٔ شفاف: این روش تازه‌سازی ثبت شبکه است، نه رجیستر شدن گوشی؛ نیاز به پشتیبانی eSIM دارد و ماندگاری‌اش روی همهٔ مدل‌ها/اپراتورها تضمین‌شده نیست.
- **هشدار محلی** (`UNUserNotificationCenter`) برای افت/بازگشت اتصال (اختیاری با اجازهٔ خودت).

### ۴) محدودیت‌های صادقانه
- اپ آنساین نمی‌تواند بی‌اجازه پروفایل نصب کند یا حالت هواپیما/بیس‌بند/مد رادیو (5G/LTE) را مستقیم عوض کند. آنتن‌یار تشخیص، تست و راهنمای دقیق می‌دهد و تغییرات را خودت در Settings تأیید می‌کنی.
- هیچ داده‌ای به بیرون ارسال نمی‌شود؛ تاریخچه و تیک‌ها فقط روی همین گوشی می‌مانند.

---

## 📦 دانلود IPA آنساین

- **Release:** https://github.com/HELBOYCODER/AntenHelper/releases/latest (فایل `AntenHelper-unsigned.ipa`)
- **Artifact بیلد:** تب Actions → آخرین اجرای سبز → Artifact با نام `AntenHelper-unsigned-ipa`

## 📲 نصب روی آیفون

۱. فایل `AntenHelper-unsigned.ipa` را از Release دانلود کن.
۲. با یکی از ابزارها امضا و نصب کن:
   - **AltStore / SideStore** (روی ویندوز/مک یا خود آیفون با سرور AltServer)
   - **Sideloadly** (ویندوز/مک)
   - **ESign / Scarlet / Feather** (مستقیم روی آیفون، با گواهی/سرتیفیکیت)
۳. بعد از نصب، اپ **«آنتن‌یار»** را باز کن.

> روی آیفون ۱۶ به بعد با iOS 16 تا نسخه‌های جدید (18/26/27) ساخته شده است (`iOS deployment target: 16.0`).

## 🛠 بیلد دستی

نیازمندی: macOS + Xcode 16+ + [XcodeGen](https://github.com/yonaskolb/XcodeGen)

```bash
brew install xcodegen
xcodegen generate
xcodebuild -project AntenHelper.xcodeproj -scheme AntenHelper -configuration Release \
  -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build
mkdir -p Payload && cp -R build/Build/Products/Release-iphoneos/AntenHelper.app Payload/
zip -r -y AntenHelper-unsigned.ipa Payload
```

یا فقط به `main` پوش کن؛ ورک‌فلو `.github/workflows/build-ipa.yml` خودش با `macos-latest` می‌سازد و Artifact + Release `v1.0.0` می‌دهد.

## 📁 ساختار پروژه

```
AntenHelper/
├── project.yml                       # XcodeGen (بدون .xcodeproj دستی)
├── .github/workflows/build-ipa.yml   # بیلد Unsigned IPA + Artifact + Release
└── AntenHelper/
    ├── App/AntenHelperApp.swift
    ├── Models/   CarrierProfile.swift · DiagnosticResult.swift · HistoryEvent.swift
    ├── Services/ NetworkMonitor.swift · NetworkDiagnostics.swift · ProfileServer.swift
    │             HistoryStore.swift · NotificationManager.swift · SystemActions.swift
    ├── Views/    RootView · DashboardView · ProfilesView · RecoveryView · HistoryView · AboutView · Theme
    └── Resources/Profiles/   anten-{mci,irancell,rightel,shatel,samantel,aptel}.mobileconfig
```

## داده‌ها و منابع
- پروفایل‌ها: [`AmyraxVPN-Main/anten`](https://github.com/AmyraxVPN-Main/anten) — iRegister 1.1
- جدول اپراتورهای ایران (MCC 432): داده‌های زندهٔ آذر/دی ۱۴۰۵
- روش eSIM موقت BetterRoaming: گزارش‌های میدانی آبان/آذر ۱۴۰۵

## مجوز
MIT — see [LICENSE](LICENSE)
