# AntenHelper v1.0.0 — آنتن‌یار (unsigned IPA)

اپ iOS SwiftUI فارسی و راست‌به‌چپ برای برگرداندن آنتن و دیباگ اینترنت آیفون ۱۶ به بعد در ایران.

## در این نسخه
- **۶ پروفایل تمیز `.mobileconfig`** (همراه اول، ایرانسل، رایتل، شاتل موبایل، سامانتل، آپتل) از `AmyraxVPN-Main/anten` (iRegister 1.1) داخل باندل اپ.
- **سرور محلی `NWListener` روی `127.0.0.1`** با پورت آزاد: تحویل پروفایل به Safari با `Content-Type: application/x-apple-aspen-config` و `Content-Disposition: attachment` + راهنمای «Allow → Settings → Profile Downloaded → Install».
- **مانیتور زندهٔ شبکه:** `NWPathMonitor` (Cellular/Wi-Fi/Offline/Constrained/Expensive) + `CTTelephonyNetworkInfo` (5G NR/LTE/3G و MCC/MNC) + شناسایی سیم‌کارت و تطبیق با جدول زندهٔ اپراتورهای ایران (MCC 432).
- **دیباگ هوشمند ایران:** تست داخلی (`digikala.com`، `aparat.com`) + بین‌الملل (`captive.apple.com`، `google.com/generate_204`، `1.1.1.1`) + DNS و نتیجهٔ هوشمند سه‌حالته.
- **ریکاوری LTE:** مسیر دقیق `Settings → Cellular → Cellular Data Options → Voice & Data → LTE`، پاک‌کردن پروفایل خراب (`Settings → General → VPN & Device Management`)، یادآوری `Cellular Data` در دو‌سیم‌کارت، دکمهٔ Settings، راهنمای شورتکات هواپیما ۷ ثانیه‌ای (`shortcuts://`).
- **چک‌لیست تعاملی «ریکاوری با eSIM موقت (BetterRoaming)»** با ۶ مرحله و ذخیرهٔ تیک‌ها + دکمهٔ باز کردن سایت + نکتهٔ شفاف.
- **تاریخچهٔ رویدادها** (قطعی/بازیابی/تغییر شبکه/دیباگ/پروفایل) با فیلتر، اشتراک‌گذاری و پاک‌کردن + هشدار محلی اختیاری.
- ساخته و بیلدشده با GitHub Actions (`macos-latest`) بدون امضا (`CODE_SIGNING_ALLOWED=NO`).

## نصب
دانلود `AntenHelper-unsigned.ipa` و امضا/نصب با AltStore، SideStore، Sideloadly، ESign یا Scarlet.
