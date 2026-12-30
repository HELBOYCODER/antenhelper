import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(spacing: 10) {
                        Image(systemName: "antenna.radiowaves.left.and.right")
                            .font(.system(size: 42, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 88, height: 88)
                            .background(
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .fill(LinearGradient(colors: [Theme.accent, Theme.accentAlt], startPoint: .topLeading, endPoint: .bottomTrailing))
                            )
                        Text("آنتن‌یار")
                            .font(.title2.weight(.bold))
                        Text("AntenHelper · نسخهٔ ۱.۰.۱ (۲)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)

                    aboutBlock(title: "این اپ چه کار می‌کند؟", icon: "checkmark.circle.fill", lines: [
                        "۷ پروفایل .mobileconfig اپراتورهای ایران را در لحظه از روی دادهٔ زندهٔ اپراتورها می‌سازد و از سرور محلی 127.0.0.1 یا فایل‌ها به Safari/Settings تحویل می‌دهد.",
                        "وضعیت زندهٔ اتصال، فناوری رادیویی و سیم‌کارت را با NWPathMonitor و CoreTelephony نشان می‌دهد.",
                        "دیباگ هوشمند: تست هم‌زمان شبکهٔ داخلی ایران (دیجی‌کالا/آپارات) و مسیر بین‌الملل (Apple/Google/Cloudflare) و DNS.",
                        "تاریخچهٔ قطعی/بازیابی/تغییر شبکه و راهنمای گام‌به‌گام ریکاوری LTE + شورتکات هواپیما + چک‌لیست eSIM موقت (BetterRoaming)."
                    ])

                    aboutBlock(title: "محدودیت‌های واقعی iOS", icon: "lock.shield.fill", lines: [
                        "اپ آنساین و بدون جیلبریک نمی‌تواند پروفایل را بی‌اجازه نصب کند؛ نصب دستی در Safari/Settings است.",
                        "اپ نمی‌تواند حالت هواپیما، بیس‌بند یا مد رادیو (5G/LTE) را مستقیم تغییر دهد.",
                        "اپ فقط صفحهٔ تنظیمات خودش را می‌تواند باز کند، نه مستقیم صفحهٔ Cellular را.",
                        "هیچ داده‌ای به سرور بیرونی ارسال نمی‌شود؛ همه‌چیز روی همین گوشی می‌ماند."
                    ])

                    aboutBlock(title: "منبع داده‌ها", icon: "doc.text.fill", lines: [
                        "سازندهٔ اختصاصی آنتن‌یار (ProfileBuilder) روی فایل دادهٔ زندهٔ Carriers.json — بدون کپی از هیچ ریپوی دیگری.",
                        "جدول اپراتورهای MCC 432 (PLMN، APN، AttachAPN/YoMo، VoLTE، IMS و باند LTE) با ذکر منبع در خود اپ — به‌روزرسانی آذر/دی ۱۴۰۵.",
                        "روش eSIM موقت BetterRoaming از گزارش‌های میدانی آبان/آذر ۱۴۰۵؛ ماندگاری روی همهٔ مدل‌ها تضمین‌شده نیست."
                    ])

                    aboutBlock(title: "ساخته‌شده در گیت‌هاب", icon: "chevron.left.forwardslash.chevron.right", lines: [
                        "ریپو: github.com/HELBOYCODER/AntenHelper",
                        "بیلد: GitHub Actions (macos-latest) بدون امضا — AntenHelper-unsigned.ipa",
                        "نصب با AltStore / SideStore / Sideloadly / ESign / Scarlet"
                    ])

                    Text("برای عرفان — آنتن‌یار ❤️")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 4)
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("درباره و محدودیت‌ها")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("بستن") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private func aboutBlock(title: String, icon: String, lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.footnote.weight(.bold))
                .foregroundStyle(Theme.accent)
            ForEach(lines, id: \.self) { line in
                HStack(alignment: .top, spacing: 8) {
                    Text("•")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(line)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
            }
        }
        .card()
    }
}
