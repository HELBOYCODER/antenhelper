# آنتن‌یار (AntenHelper) 📡

اپ iOS **SwiftUI فارسی و راست‌به‌چپ** برای برگرداندن آنتن و دیباگ اینترنت آیفون **۱۶ به بعد** در ایران — ساخته‌شده و بیلدشده به‌صورت خودکار با **GitHub Actions** و خروجی **`.ipa` آنساین (unsigned)**.

> ⚠️ این اپ آنساین است و در App Store نیست. با AltStore / SideStore / Sideloadly / ESign / Scarlet روی گوشی خودت امضا و نصبش می‌کنی.

---

## ✨ قابلیت‌ها

### ۱) پروفایل‌ساز اختصاصی آنتن‌یار (بدون فایل آماده و بدون کپی از ریپوی دیگر)

در نسخهٔ **۱٫۰٫۱** هیچ فایل `.mobileconfig` آماده‌ای در باندل اپ نیست. همهٔ پروفایل‌ها **در لحظه** توسط `Services/ProfileBuilder.swift` و فقط از روی دادهٔ زندهٔ `Resources/Carriers.json` ساخته می‌شوند:

- `PayloadType`: `com.apple.cellular` (پیلود رسمی اپل)
- `PayloadOrganization`: `AntenHelper` · `PayloadDisplayName`: «آنتن‌یار — <اپراتور>»
- `PayloadIdentifier`: `ir.antenhelper.profile.<UUID>` (UUID ثابت و اختصاصی هر اپراتور)
- پیلود داخلی: `ir.antenhelper.cellular.<UUID>` با کلیدهای `APNs` و (در صورت وجود) `AttachAPN`
- `ConsentText` فارسی، `PayloadRemovalDisallowed = false`

| اپراتور | PLMN | نوع | APN | پروتکل / احراز | نکته |
|---|---|---|---|---|---|
| همراه اول (MCI) | `432-11` (IRN11) | MNO | `mcinet` | IPv4+IPv6 · PAP | `ims` برای VoLTE · کد `*10*2451#` |
| ایرانسل (MTN) | `432-35` (IRNMI) | MNO | `mtnirancell` | IPv4 · PAP | `AttachAPN: mtnirancell` · VoLTE پیش‌فرض فعال |
| رایتل (RighTel) | `432-20` (IRNTT) | MNO | `rightel` (RighTel) | IPv4+IPv6 · PAP | بدون 2G · 5G در تهران/مشهد/شیراز |
| شاتل موبایل | `432-08` | MVNO | `shatelmobile` | IPv4+IPv6 · PAP | Username: `shatelmobile` · IMS: `SHM-IMS` |
| سامانتل | `432-10` | MVNO | `samantel` | IPv4+IPv6 · PAP | روی رایتل · کد `#5*9*` |
| آپتل (ApTel) | `432-02` | MVNO | `aptel` (ApTel) | IPv4+IPv6 · PAP | روی همراه اول و ایرانسل · کد `#5*99*` |
| لوتوس‌تل (LotusTel) | `432-03` | MVNO | `lotustel` (جایگزین `mcinet`) | IPv4+IPv6 · PAP | **تازه اضافه شد** — روی بستر همراه اول، ۰۹۹۹۰ |

اپراتورهای دیگر با MCC 432 (آرین‌تل، اسمارت‌کام، فناپ موبایل، تالیا، های‌وب، مبین‌نت، زی‌تل، آسیاتک، شاتل TD-LTE و کیش‌سل‌پارس) با منبع در بخش «اپراتورهای دیگر MCC 432 (بدون پروفایل)» داخل اپ می‌آیند؛ اگر APN عمومی‌شان با منبع معتبر تأیید نشده باشد، برایشان پروفایل ساخته نمی‌شود تا مقدار حدسی روی گوشی ننشیند.

> سازگاری با ورک‌فلوی قدیمی بیلد: ورک‌فلوی `build-ipa.yml` (همان نسخهٔ v1.0.0، دست‌نخورده) در گام «Verify IPA contents» وجود شش فایل با نام قدیمی `anten-<id>.mobileconfig` را داخل IPA بررسی می‌کند. برای همین، مرحلهٔ `postBuildScripts` در `project.yml` با اسکریپت `scripts/generate_buildtime_profiles.py` همان شش پروفایل را در مرحلهٔ بیلد از روی همان `Carriers.json` و با همان ساختار `ProfileBuilder` (`PayloadOrganization: AntenHelper`) داخل بستهٔ اپ تولید می‌کند. اپ در زمان اجرا از این فایل‌ها استفاده نمی‌کند؛ منبع اجرایی همان `Carriers.json` + `ProfileBuilder` است.

**تحویل پروفایل به دو مسیر:**
1. **سرور محلی `NWListener` روی `127.0.0.1` با پورت آزاد** → با زدن «نصب پروفایل»، `http://127.0.0.1:<port>/antenhelper-<id>.mobileconfig` در مرورگر پیش‌فرض باز می‌شود؛ سرور فقط `Content-Type: application/x-apple-aspen-config` می‌فرستد (بدون `Content-Disposition: attachment`، چون Safari با آن فایل را فقط «دانلود» می‌کند) و به‌کمک `beginBackgroundTask` وقتی اپ به پس‌زمینه می‌رود چند ده ثانیه زنده می‌ماند.
2. **ذخیره / اشتراک فایل** → همان پروفایل در `Documents/Profiles/antenhelper-<id>.mobileconfig` نوشته می‌شود و Share Sheet باز می‌شود («ذخیره در فایل‌ها»، AirDrop، …). فایل از اپ «فایل‌ها» باز می‌شود و همان مسیر Profile Downloaded → Install را می‌دهد. این مسیر به Safari پیش‌فرض بودن گوشی وابسته نیست.

### ۲) چرا پروفایل گاهی «دانلود می‌شود ولی نصب نمی‌شود»؟ (چک‌لیست داخل اپ)

- **فقط Safari** پروفایل را به Settings تحویل می‌دهد؛ Chrome/Firefox/مرورگر پیش‌فرض دیگر فقط فایل را در «فایل‌ها» دانلود می‌کند و `Profile Downloaded` هرگز ظاهر نمی‌شود. (اپ راهنمای تغییر مرورگر پیش‌فرض و مسیر جایگزین «فایل‌ها» را نشان می‌دهد.)
- **۸ دقیقه مهلت:** اگر پروفایل دانلودشده تا ۸ دقیقه نصب نشود، iOS خودکار پاکش می‌کند.
- **یکی در هر زمان:** فقط یک پروفایل «آمادهٔ نصب» می‌ماند؛ دانلود پروفایل دوم اولی را جایگزین می‌کند.
- **تنها یک پیلود سلولار:** بیش از یک `com.apple.cellular` همزمان نصب نمی‌شود و اگر APN payload قدیمی نصب باشد نصب شکست می‌خورد؛ باید پروفایل آنتن/APN قبلی از Settings → General → VPN & Device Management حذف شود (در iOS 27: VPN, DNS & Device Management).
- **Stolen Device Protection:** بیرون از مکان آشنا، نصب پروفایل تا خاموش‌کردن موقت آن ممکن نیست (Settings → Face ID & Passcode).
- **Lockdown Mode:** نصب هر پروفایلی را می‌بندد (Settings → Privacy & Security → Lockdown Mode).
- **رمز دستگاه:** گوشی باید رمز داشته باشد و هنگام نصب قفل نباشد؛ Apple: «Profile installation fails when the device is locked with a passcode».
- **نصب دستی بدون MDM مجاز است:** سند فعلی اپل برای `com.apple.cellular`: `Allow manual install: iOS, watchOS` و `Requires supervision: N/A`؛ پروفایل‌های APN اپراتورهای ژاپنی هم به همین شکل روی آیفون عادی نصب می‌شوند. جدول قدیمی Deployment Guide («Device/Automated Device Enrollment») دربارهٔ کانال تحویل MDM است، نه منع نصب دستی.

### ۳) مانیتور زندهٔ آنتن و اینترنت
- `NWPathMonitor`: تشخیص زندهٔ `Cellular` / `Wi-Fi` / `Offline` / `Constrained` / `Expensive`.
- `CTTelephonyNetworkInfo` (CoreTelephony): فناوری شبکهٔ رادیویی (`5G NR` / `LTE` / `3G` / …) و شناسایی سیم‌کارت از روی MCC/MNC و تطبیق با جدول زندهٔ ایران.
- **دیباگ هوشمند ایران (داخلی vs بین‌الملل)** با دکمهٔ «تست و دیباگ الان»:
  - شبکهٔ داخلی ایران: `digikala.com` و `aparat.com`
  - مسیر بین‌الملل: `captive.apple.com`، `google.com/generate_204`، `1.1.1.1`
  - DNS: `captive.apple.com`، `www.google.com`، `www.digikala.com`
  - نتیجهٔ هوشمند سه‌حالته + تاریخچهٔ رویدادها.

### ۴) مرکز ریکاوری LTE
- مسیر دقیق iOS: `Settings → Cellular → Cellular Data Options → Voice & Data → LTE`
- پاک‌کردن پروفایل‌های خراب قبلی: `Settings → General → VPN & Device Management`
- یادآوری خط اینترنت درست در آیفون دو‌سیم‌کارت: `Settings → Cellular → Cellular Data`
- دکمهٔ «باز کردن تنظیمات (Settings)»
- راهنمای شورتکات ۲ مرحله‌ای هواپیما + `shortcuts://`
- **چک‌لیست تعاملی «ریکاوری با eSIM موقت (BetterRoaming)»** (۶ مرحله با ذخیرهٔ تیک‌ها) + نکتهٔ شفاف.
- **هشدار محلی** (`UNUserNotificationCenter`) برای افت/بازگشت اتصال (اختیاری).

### ۵) محدودیت‌های صادقانه
- اپ آنساین نمی‌تواند بی‌اجازه پروفایل نصب کند یا حالت هواپیما/بیس‌بند/مد رادیو (5G/LTE) را مستقیم عوض کند؛ آنتن‌یار تشخیص، تست، ساخت پروفایل و راهنمای دقیق می‌دهد و نصب را خودت در Settings تأیید می‌کنی.
- پروفایل سلولار روی «سیم‌کارت دادهٔ انتخاب‌شده» اعمال می‌شود؛ در آیفون دو‌سیم‌کارت مطمئن شو خط دیتا همان اپراتوری است که پروفایلش را نصب کرده‌ای.
- هیچ داده‌ای به بیرون ارسال نمی‌شود؛ تاریخچه و تیک‌ها فقط روی همین گوشی می‌مانند.

---

## 📦 دانلود IPA آنساین

- **Release:** https://github.com/HELBOYCODER/AntenHelper/releases/latest (فایل `AntenHelper-unsigned.ipa`)
- **Artifact بیلد:** تب Actions → آخرین اجرای سبز → Artifact با نام `AntenHelper-unsigned-ipa`
- نسخه‌ها: `v1.0.1` (این نسخه) · `v1.0.0` (اولین نسخه)

## 📲 نصب روی آیفون

۱. فایل `AntenHelper-unsigned.ipa` را از Release دانلود کن.
۲. با یکی از ابزارها امضا و نصب کن: AltStore / SideStore، Sideloadly، یا ESign / Scarlet / Feather.
۳. بعد از نصب، اپ **«آنتن‌یار»** را باز کن.

### بعد از باز کردن اپ، برای نصب پروفایل:
۱. در تب «پروفایل‌ها» اپراتور خودت را پیدا کن و «نصب پروفایل» را بزن.
۲. در Safari روی **Allow** بزن.
۳. به **Settings** برو و بالای صفحه **Profile Downloaded** را بزن (اگر نبود: General → VPN & Device Management؛ در iOS 27: VPN, DNS & Device Management).
۴. **Install** → رمز گوشی → **Install**. باید نام سازنده `AntenHelper` و نام «آنتن‌یار — اپراتور» را ببینی.
۵. اگر `Profile Downloaded` ظاهر نشد، از دکمهٔ «ذخیره / اشتراک فایل .mobileconfig» استفاده کن و فایل را از اپ «فایل‌ها» باز کن؛ چک‌لیست کامل داخل تب «پروفایل‌ها» است.

> ساخته شده با `iOS deployment target: 16.0` و تست‌شده در مسیر بیلد برای iOS 16 تا iOS 26/27.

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

یا فقط به `main` پوش کن؛ ورک‌فلو `.github/workflows/build-ipa.yml` خودش با `macos-latest` می‌سازد و Artifact + Release `v1.0.1` می‌دهد.

## 📁 ساختار پروژه

```
AntenHelper/
├── project.yml                       # XcodeGen (بدون .xcodeproj دستی)
├── .github/workflows/build-ipa.yml   # همان ورک‌فلوی v1.0.0 (دست‌نخورده): بیلد Unsigned IPA + Artifact + Release v1.0.0
├── scripts/generate_buildtime_profiles.py  # آینهٔ بیلد-تایم ProfileBuilder برای گام Verify ورک‌فلوی قدیمی
└── AntenHelper/
    ├── App/AntenHelperApp.swift
    ├── Models/   CarrierProfile.swift · DiagnosticResult.swift · HistoryEvent.swift
    ├── Services/ ProfileBuilder.swift (پروفایل‌ساز اختصاصی) · ProfileServer.swift
    │             NetworkMonitor.swift · NetworkDiagnostics.swift
    │             HistoryStore.swift · NotificationManager.swift · SystemActions.swift
    ├── Views/    RootView · DashboardView · ProfilesView · RecoveryView · HistoryView · AboutView · Theme
    └── Resources/  Carriers.json (دادهٔ زندهٔ اپراتورها + منابع) · Assets.xcassets
```

## داده‌ها و منابع

- **دادهٔ اپراتورها:** `Resources/Carriers.json` — به‌روزرسانی ۹ دی ۱۴۰۵ (۳۰ دسامبر ۲۰۲۶)؛ برای هر اپراتور منبع (سایت رسمی، ویکی‌پدیا MCC/MNC، MCC-MNC.org، گزارش‌های ۱۴۰۵/۲۰۲۶) در خود فایل ثبت است و داخل اپ نمایش داده می‌شود.
- **سندهای اپل:** Configuration Profile Reference (بخش Cellular Payload) · Apple Developer Documentation «Cellular» («Allow manual install: iOS, watchOS»، «Requires supervision: N/A») · Apple Support 102400 «Install a configuration profile on your iPhone, iPad, or Apple Vision Pro» (۲۰۲۶: مهلت ۸ دقیقه، یک پروفایل آمادهٔ نصب، Stolen Device Protection) · Apple Support 105120 «About Lockdown Mode» (۲۰۲۶).
- **روش eSIM موقت BetterRoaming:** گزارش‌های میدانی آبان/آذر ۱۴۰۵.

## مجوز
MIT — see [LICENSE](LICENSE)
