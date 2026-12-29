import SwiftUI

struct RecoveryView: View {
    @EnvironmentObject private var history: HistoryStore
    @EnvironmentObject private var notifications: NotificationManager

    // چک‌لیست تعاملی eSIM موقت (BetterRoaming)
    @AppStorage("ir.antenhelper.esim.step1") private var esimStep1 = false
    @AppStorage("ir.antenhelper.esim.step2") private var esimStep2 = false
    @AppStorage("ir.antenhelper.esim.step3") private var esimStep3 = false
    @AppStorage("ir.antenhelper.esim.step4") private var esimStep4 = false
    @AppStorage("ir.antenhelper.esim.step5") private var esimStep5 = false
    @AppStorage("ir.antenhelper.esim.step6") private var esimStep6 = false

    private static let esimKeys: [String] = [
        "ir.antenhelper.esim.step1",
        "ir.antenhelper.esim.step2",
        "ir.antenhelper.esim.step3",
        "ir.antenhelper.esim.step4",
        "ir.antenhelper.esim.step5",
        "ir.antenhelper.esim.step6"
    ]
    private static let esimLoggedKey = "ir.antenhelper.esim.logged"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    headerCard
                    lteStepsCard
                    shortcutsCard
                    betterRoamingCard
                    notificationsCard
                    limitsCard
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("ریکاوری LTE")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Header

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "arrow.counterclockwise.circle.fill")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(.white)
                VStack(alignment: .leading, spacing: 2) {
                    Text("برگرداندن آنتن به LTE")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                    Text("راهنمای واقعی و امن برای آیفون ۱۶ به بعد در ایران")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.92))
                }
                Spacer(minLength: 0)
            }
            Text("ترتیب پیشنهادی: اول دیباگ هوشمند در تب «وضعیت» → اگر دیتا/آنتن قطع بود، گام‌های زیر → اگر شبکهٔ ملی وصل بود ولی بین‌الملل نه، آنتن سالم است و نیازی به دستکاری آنتن نیست.")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.95))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(LinearGradient(colors: [Theme.accentAlt, Theme.accent], startPoint: .topLeading, endPoint: .bottomTrailing))
        )
    }

    // MARK: - LTE steps

    private var lteStepsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionTitle(text: "گام‌های سریع ریکاوری LTE", icon: "wrench.and.screwdriver.fill")

            StepRow(
                number: 1,
                title: "حالت هواپیما ۵ تا ۱۰ ثانیه",
                detail: "حالت هواپیما را روشن کن، ۵ تا ۱۰ ثانیه صبر کن و خاموش کن؛ گوشی مجبور می‌شود دوباره به شبکه ثبت (Attach) شود.",
                icon: "airplane"
            )
            StepRow(
                number: 2,
                title: "اجبار LTE از مسیر دقیق iOS",
                detail: "Settings → Cellular → Cellular Data Options → Voice & Data → LTE. (اگر روی 5G Auto گیر کرده، همین مسیر آنتن را به LTE برمی‌گرداند.)",
                icon: "antenna.radiowaves.left.and.right"
            )
            StepRow(
                number: 3,
                title: "پاک‌کردن پروفایل‌های خراب قبلی",
                detail: "Settings → General → VPN & Device Management → پروفایل «آنتن» → Remove Profile. سپس از تب «پروفایل‌ها» پروفایل تازه را نصب کن.",
                icon: "trash"
            )
            StepRow(
                number: 4,
                title: "خط اینترنت درست در دو‌سیم‌کارت",
                detail: "در آیفون‌های دو‌سیم‌کارت به Settings → Cellular → Cellular Data برو و مطمئن شو خط اینترنت روی سیم‌کارت درست (همان که APN دارد) انتخاب شده است.",
                icon: "simcard.2"
            )
            StepRow(
                number: 5,
                title: "Roaming و ری‌استارت",
                detail: "Data Roaming را یک بار خاموش/روشن کن. اگر باز هم نشد، iPhone را ری‌استارت کن و دوباره تست دیباگ بگیر.",
                icon: "arrow.triangle.2.circlepath"
            )

            Divider()

            VStack(spacing: 10) {
                Button {
                    history.add(.recovery, title: "باز کردن تنظیمات (Settings)", detail: "iOS فقط اجازهٔ باز کردن صفحهٔ تنظیمات همین اپ را می‌دهد؛ Cellular را از خود Settings برو")
                    SystemActions.openAppSettings()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "gearshape.fill")
                        Text("باز کردن تنظیمات (Settings)")
                            .fontWeight(.semibold)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 14)
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(.white)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Theme.accentAlt))
                }

                Text("نکتهٔ iOS: اپ‌ها نمی‌توانند مستقیم صفحهٔ Cellular را باز کنند؛ این دکمه صفحهٔ تنظیمات این اپ را باز می‌کند و از آن‌جا به Cellular برو.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .card()
    }

    // MARK: - Shortcuts

    private var shortcutsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(text: "شورتکات آماده: حالت هواپیما ۷ ثانیه‌ای", icon: "square.stack.3d.up.fill")
            Text("یک شورتکات ۲ مرحله‌ای در اپ Shortcuts بساز تا ریکاوری با یک تپ انجام شود:")
                .font(.footnote)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 8) {
                shortcutLine("۱", "اپ Shortcuts → دکمهٔ + → Add Action")
                shortcutLine("۲", "Set Airplane Mode → Turn On")
                shortcutLine("۳", "Wait → 7 seconds")
                shortcutLine("۴", "Set Airplane Mode → Turn Off")
                shortcutLine("۵", "نام «ریکاوری آنتن» بگذار و به Back Tap یا آیکون صفحهٔ خانه وصلش کن")
            }

            Button {
                history.add(.recovery, title: "باز کردن اپ Shortcuts", detail: "برای ساخت یا اجرای شورتکات حالت هواپیما")
                SystemActions.openShortcuts()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "link")
                    Text("باز کردن اپ Shortcuts")
                        .fontWeight(.semibold)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity)
                .foregroundStyle(Theme.accentAlt)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(Theme.accentAlt.opacity(0.5), lineWidth: 1.5)
                )
            }

            Text("iOS به اپ‌های عادی اجازه نمی‌دهد شورتکات را بدون تأیید خودت اجرا کنند؛ پس اجرای نهایی با یک تپ خودت در اپ Shortcuts یا Back Tap است.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card()
    }

    private func shortcutLine(_ number: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(number)
                .font(.caption2.weight(.bold))
                .foregroundStyle(Theme.accentAlt)
                .frame(width: 20, height: 20)
                .background(Circle().fill(Theme.accentAlt.opacity(0.14)))
            Text(text)
                .font(.footnote)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }

    // MARK: - BetterRoaming temporary eSIM checklist

    private var esimDoneCount: Int {
        Self.esimKeys.filter { UserDefaults.standard.bool(forKey: $0) }.count
    }

    private var allESIMDone: Bool {
        esimDoneCount == Self.esimKeys.count
    }

    private var betterRoamingCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(text: "ریکاوری با eSIM موقت (BetterRoaming)", icon: "simcard.fill")
            Text("روش میدانی گزارش‌شده برای آیفون ۱۶/۱۷/۱۸ رجیسترنشده در ایران (پست‌های واقعی آبان و آذر ۱۴۰۵): یک eSIM دادهٔ موقت رایگان ثبت شبکه را تازه می‌کند و بعد سیم‌کارت ایرانی دوباره آنتن می‌گیرد. مراحل را به ترتیب تیک بزن.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                ProgressView(value: Double(esimDoneCount), total: Double(Self.esimKeys.count))
                    .tint(Theme.accent)
                Text("\(faDigits(esimDoneCount)) از \(faDigits(Self.esimKeys.count))")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.accent)
            }

            VStack(spacing: 8) {
                esimToggle(1, $esimStep1,
                           title: "۱. اتصال به Wi-Fi و تنظیم LTE",
                           detail: "به Wi-Fi وصل شو و مسیر Settings → Cellular → Voice & Data → LTE را انتخاب کن.")
                esimToggle(2, $esimStep2,
                           title: "۲. خارج کردن سیم‌کارت فیزیکی ایرانی",
                           detail: "سیم‌کارت ایرانی را از گوشی خارج کن (یا خط را خاموش کن).")
                esimToggle(3, $esimStep3,
                           title: "۳. نصب رایگان eSIM از BetterRoaming",
                           detail: "سایت BetterRoaming را باز کن ← Get free eSIM ← Activate ← Data only ← Not now (بدون خرید بسته).")
                esimToggle(4, $esimStep4,
                           title: "۴. صبر تا ثبت eSIM روی گوشی",
                           detail: "چند دقیقه صبر کن تا پروفایل eSIM روی گوشی ثبت/شناسایی شود.")
                esimToggle(5, $esimStep5,
                           title: "۵. برگرداندن سیم‌کارت ایرانی",
                           detail: "سیم‌کارت ایرانی را دوباره بگذار و صبر کن تا آنتن، LTE، تماس و پیامک برگردد.")
                esimToggle(6, $esimStep6,
                           title: "۶. حذف eSIM موقت",
                           detail: "پس از برگشت آنتن: Settings → Cellular → BetterRoaming → Delete eSIM.")
            }

            HStack(spacing: 10) {
                Button {
                    openBetterRoaming()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "safari.fill")
                        Text("باز کردن BetterRoaming")
                            .fontWeight(.semibold)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 14)
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(.white)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Theme.accent))
                }
            }

            if allESIMDone {
                Label("چک‌لیست کامل شد. حالا در تب «وضعیت» دکمهٔ «تست و دیباگ الان» را بزن.", systemImage: "checkmark.circle.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.green)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button(role: .destructive) {
                resetESIMChecklist()
            } label: {
                Label("پاک کردن تیک‌ها / شروع از نو", systemImage: "arrow.counterclockwise")
                    .font(.caption.weight(.semibold))
            }
            .disabled(esimDoneCount == 0)

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                Label("نکتهٔ شفاف", systemImage: "info.circle.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Theme.warning)
                Text("این روش فقط برای تازه‌سازی ثبت شبکه (re-attach) است؛ به معنی رجیستر شدن گوشی نیست. نیاز به پشتیبانی از eSIM دارد و ماندگاری آن روی همهٔ مدل‌ها و اپراتورها تضمین‌شده نیست. قیمت/شرایط BetterRoaming هم ممکن است تغییر کند؛ در مرحلهٔ «Data only ← Not now» هیچ خرید یا پرداختی انجام نده.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .card()
    }

    private func esimToggle(_ index: Int, _ binding: Binding<Bool>, title: String, detail: String) -> some View {
        Button {
            binding.wrappedValue.toggle()
            checkESIMCompletion()
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: binding.wrappedValue ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(binding.wrappedValue ? Theme.accent : Color.secondary)
                    .font(.system(size: 20, weight: .semibold))
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)
                    Text(detail)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(binding.wrappedValue ? Theme.accent.opacity(0.10) : Color(.tertiarySystemGroupedBackground))
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityValue(binding.wrappedValue ? "انجام شد" : "انجام نشده")
    }

    private func openBetterRoaming() {
        guard let url = URL(string: "https://www.betterroaming.com") else { return }
        history.add(.recovery, title: "باز کردن BetterRoaming", detail: "برای نصب eSIM موقت رایگان (Data only ← Not now)")
        SystemActions.open(url)
    }

    private func checkESIMCompletion() {
        let logged = UserDefaults.standard.bool(forKey: Self.esimLoggedKey)
        if allESIMDone && !logged {
            UserDefaults.standard.set(true, forKey: Self.esimLoggedKey)
            history.add(
                .recovery,
                title: "چک‌لیست eSIM موقت (BetterRoaming) کامل شد",
                detail: "هر ۶ مرحله تیک خورد — اگر آنتن برگشت، در تب «وضعیت» تست دیباگ بگیر"
            )
        } else if !allESIMDone && logged {
            UserDefaults.standard.set(false, forKey: Self.esimLoggedKey)
        }
    }

    private func resetESIMChecklist() {
        for key in Self.esimKeys {
            UserDefaults.standard.set(false, forKey: key)
        }
        UserDefaults.standard.set(false, forKey: Self.esimLoggedKey)
    }

    // MARK: - Notifications

    private var notificationsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(text: "هشدار محلی افت و بازگشت اتصال", icon: "bell.badge.fill")
            Toggle(isOn: Binding(
                get: { notifications.isEnabled },
                set: { newValue in notifications.setEnabled(newValue) }
            )) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("اعلان افت/بازگشت اتصال")
                        .font(.footnote.weight(.semibold))
                    Text("وضعیت اجازه: \(notifications.authorizationStatus)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .tint(Theme.accent)

            Text("اعلان‌ها فقط وقتی آنتن‌یار باز است و اتصال قطع/وصل می‌شود (یا دیباگ مشکل را نشان دهد) ارسال می‌شوند و روی همین گوشی می‌مانند.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card()
    }

    // MARK: - Limits (honest)

    private var limitsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("محدودیت‌های واقعی iOS (اپ آنساین، بدون جیلبریک)", systemImage: "lock.shield.fill")
                .font(.footnote.weight(.bold))
                .foregroundStyle(Theme.warning)
            bullet("هیچ اپ آنساینی نمی‌تواند پروفایل را بی‌اجازه نصب کند؛ نصب از Safari و با تأیید «Allow → Install» خودت انجام می‌شود.")
            bullet("اپ نمی‌تواند حالت هواپیما، بیس‌بند یا مد رادیو (5G/LTE) را مستقیم عوض کند؛ فقط مسیر دقیق Settings و شورتکات را آماده می‌کند.")
            bullet("اپ نمی‌تواند صفحهٔ Cellular را مستقیم باز کند؛ فقط Settings همین اپ با URL رسمی باز می‌شود.")
            bullet("هیچ داده‌ای به بیرون ارسال نمی‌شود؛ تاریخچه و تیک‌ها فقط در UserDefaults همین گوشی ذخیره می‌شوند.")
        }
        .card()
    }

    private func bullet(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text("•")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(text)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }
}
