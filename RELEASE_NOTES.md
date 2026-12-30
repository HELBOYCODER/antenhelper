# AntenHelper v1.0.1 — آنتن‌یار (unsigned IPA)

اپ iOS SwiftUI فارسی و راست‌به‌چپ برای برگرداندن آنتن و دیباگ اینترنت آیفون ۱۶ به بعد در ایران.

## تغییرات اصلی نسبت به v1.0.0

### ۱) پروفایل‌ساز اختصاصی آنتن‌یار جای فایل‌های کپی‌شده را گرفت
- شش فایل `.mobileconfig` که قبلاً عیناً از `AmyraxVPN-Main/anten` (iRegister 1.1) برداشته شده بود **از باندل اپ حذف شد**.
- `Services/ProfileBuilder.swift` اضافه شد: پروفایل را در لحظه با XML plist از روی دادهٔ زندهٔ `Resources/Carriers.json` می‌سازد:
  - `PayloadType`: `com.apple.cellular` · `PayloadOrganization`: `AntenHelper`
  - `PayloadDisplayName`: «آنتن‌یار — <اپراتور>» · `ConsentText` فارسی · `PayloadRemovalDisallowed = false`
  - `PayloadIdentifier`: `ir.antenhelper.profile.<UUID>` و پیلود داخلی `ir.antenhelper.cellular.<UUID>` (UUIDهای ثابت و اختصاصی آنتن‌یار)
  - کلیدهای APN دقیقاً مطابق سند اپل: `Name`, `AuthenticationType`, `Username`, `Password`, `AllowedProtocolMask`, `AllowedProtocolMaskInRoaming`, `AllowedProtocolMaskInDomesticRoaming`, `EnableXLAT464` و `AttachAPN` (`Name`, `AuthenticationType`, `AllowedProtocolMask`)
- `ProfileServer` و `ProfilesView` به سازنده وصل شدند؛ لینک‌های سرور محلی همیشه از سازنده تغذیه می‌شوند (`/antenhelper-<id>.mobileconfig`).

### ۲) دادهٔ زندهٔ اپراتورها (آذر/دی ۱۴۰۵ — دسامبر ۲۰۲۶)
- `Resources/Carriers.json` تنها منبع داده است؛ برای هر اپراتور PLMN، APN، AttachAPN/YoMo، احراز هویت، ماسک پروتکل، IMS/VoLTE، باند LTE، فناوری‌ها و فهرست منابع ثبت شده.
- اپراتور **لوتوس‌تل (432-03، ۰۹۹۹۰)** تازه به جدول اضافه شد (APN `lotustel`، جایگزین `mcinet`، روی بستر همراه اول).
- تفاوت‌های دادهٔ تازه با نسخهٔ قبل: شاتل موبایل با Username `shatelmobile` و IMS `SHM-IMS`؛ همراه اول با APN `ims` برای VoLTE و کد `*10*2451#`؛ ایرانسل VoLTE پیش‌فرض فعال (گزارش دسامبر ۲۰۲۶) و AttachAPN `mtnirancell`؛ رایتل 5G در تهران/مشهد/شیراز؛ سامانتل روی رایتل (کد `#5*9*`).
- ۱۰ شبکهٔ دیگر با MCC 432 (آرین‌تل، اسمارت‌کام، فناپ موبایل، تالیا، های‌وب، مبین‌نت، زی‌تل، آسیاتک، شاتل TD-LTE، کیش‌سل‌پارس) با منبع در بخش «اپراتورهای دیگر MCC 432 (بدون پروفایل)» نمایش داده می‌شوند؛ برای شبکه‌هایی که APN عمومی‌شان با منبع معتبر تأیید نشد پروفایل ساخته نمی‌شود.

### ۳) رفع علت‌های «دانلود می‌شود ولی نصب نمی‌شود»
- **حذف `Content-Disposition: attachment`** از پاسخ سرور محلی: Safari با این هدر فایل را فقط «دانلود» می‌کند (در «فایل‌ها») و به Settings نمی‌فرستد؛ حالا فقط `Content-Type: application/x-apple-aspen-config` فرستاده می‌شود.
- **`beginBackgroundTask` برای سرور محلی:** وقتی اپ با `openURL` به Safari می‌رود به پس‌زمینه می‌رود و iOS سرور را معلق می‌کرد؛ حالا سرور حدود ۳۰ ثانیه زنده می‌ماند تا Safari پاسخ را بگیرد.
- **مسیر جایگزین «ذخیره / اشتراک فایل .mobileconfig»:** فایل در `Documents/Profiles` نوشته می‌شود و Share Sheet باز می‌شود (ذخیره در فایل‌ها، AirDrop)؛ از اپ «فایل‌ها» باز می‌شود و به `Profile Downloaded` می‌رسد. `UIFileSharingEnabled` و `LSSupportsOpeningDocumentsInPlace` اضافه شد.
- **چک‌لیست صادقانهٔ نصب داخل تب «پروفایل‌ها»:** فقط Safari پروفایل را به Settings می‌دهد (Chrome/Firefox فقط دانلود می‌کنند)، مهلت ۸ دقیقه، تنها یک پروفایل آمادهٔ نصب همزمان، تنها یک پیلود سلولار همزمان (حذف پروفایل APN قدیمی)، Stolen Device Protection، Lockdown Mode، و لزوم رمز/باز بودن دستگاه.
- راهنمای گام‌به‌گام با نام‌های iOS 26/27 به‌روز شد (`Settings → Profile Downloaded`؛ `General → VPN & Device Management`؛ در iOS 27: `VPN, DNS & Device Management`).
- صحت نصب دستی پیلود سلولار روی آیفون بدون supervision: سند فعلی اپل برای `com.apple.cellular` می‌گوید `Allow manual install: iOS, watchOS` و `Requires supervision: N/A`؛ کلیدهای `AllowedProtocolMask*` هم معتبرند (integer؛ فقط در صورت رشته‌بودن پروفایل نامعتبر می‌شود).

### ۴) سایر
- نسخه `1.0.1 (2)`؛ ورک‌فلوی `build-ipa.yml` دست‌نخورده مانده است. چون گام «Verify IPA contents» آن وجود شش فایل با نام قدیمی `anten-<id>.mobileconfig` را در IPA بررسی می‌کند، `postBuildScripts` در `project.yml` با `scripts/generate_buildtime_profiles.py` همان شش پروفایل را در مرحلهٔ بیلد از روی `Carriers.json` و با همان ساختار ProfileBuilder تولید می‌کند (اپ در زمان اجرا از آن‌ها استفاده نمی‌کند؛ منبع اجرایی Carriers.json + ProfileBuilder است). Release نسخهٔ جدید `v1.0.1` جداگانه از همین بیلد منتشر شد.
- صفحهٔ «درباره» و فوتر داشبورد به‌روز شدند؛ `DashboardView` با مدل دادهٔ جدید سازگار است.

## نصب
دانلود `AntenHelper-unsigned.ipa` و امضا/نصب با AltStore، SideStore، Sideloadly، ESign یا Scarlet.

بعد از نصب: تب «پروفایل‌ها» → «نصب پروفایل» → در Safari «Allow» → Settings → «Profile Downloaded» → Install → رمز گوشی → Install (ظرف ۸ دقیقه).
