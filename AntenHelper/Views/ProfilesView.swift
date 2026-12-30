import SwiftUI
import UIKit

struct ProfilesView: View {
    @EnvironmentObject private var server: ProfileServer
    @EnvironmentObject private var history: HistoryStore
    @Environment(\.openURL) private var openURL

    @State private var activeSheet: ActiveSheet?
    @State private var alertMessage: String?
    @State private var showOtherNetworks = false

    private enum ActiveSheet: Identifiable {
        case guide(CarrierProfile)
        case share(URL)

        var id: String {
            switch self {
            case .guide(let carrier): return "guide-\(carrier.id)"
            case .share(let url): return "share-\(url.lastPathComponent)"
            }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    if !CarrierCatalog.isLoaded {
                        dataErrorCard
                    }
                    serverCard
                    checklistCard
                    ForEach(CarrierCatalog.all) { carrier in
                        carrierCard(carrier)
                    }
                    otherNetworksCard
                    sourceNote
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("پروفایل‌های اپراتور")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $activeSheet) { sheet in
                switch sheet {
                case .guide(let carrier):
                    guideSheet(for: carrier)
                case .share(let url):
                    ShareSheetView(items: [url])
                }
            }
            .alert("خطا", isPresented: Binding(
                get: { alertMessage != nil },
                set: { if !$0 { alertMessage = nil } }
            )) {
                Button("باشه", role: .cancel) { alertMessage = nil }
            } message: {
                Text(alertMessage ?? "")
            }
        }
    }

    // MARK: - Error / server / checklist cards

    private var dataErrorCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("فایل دادهٔ اپراتورها پیدا نشد", systemImage: "exclamationmark.triangle.fill")
                .font(.headline)
                .foregroundStyle(Theme.danger)
            Text("فایل Carriers.json در باندل اپ نیست؛ بدون این فایل پروفایلی ساخته نمی‌شود. اپ را دوباره نصب کن یا نسخهٔ جدید را بگیر.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .card()
    }

    private var serverCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(text: "سرور محلی پروفایل (127.0.0.1)", icon: "server.rack")
            HStack(spacing: 8) {
                Circle()
                    .fill(server.isRunning ? Color.green : Color.orange)
                    .frame(width: 10, height: 10)
                if server.isRunning, let port = server.port {
                    Text("فعال روی 127.0.0.1:\(faDigits(Int(port)))")
                        .font(.footnote.weight(.semibold))
                } else {
                    Text("خاموش — با زدن «نصب پروفایل» خودکار روشن می‌شود")
                        .font(.footnote.weight(.semibold))
                }
                Spacer(minLength: 0)
            }
            if let error = server.lastError {
                Text(error)
                    .font(.caption2)
                    .foregroundStyle(Theme.warning)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if server.isRunning, let base = server.baseURL {
                HStack(spacing: 8) {
                    Text(base.absoluteString)
                        .font(.caption2.monospaced())
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Spacer(minLength: 0)
                    Button("کپی لینک") {
                        UIPasteboard.general.string = base.absoluteString
                        history.add(.profile, title: "کپی آدرس سرور محلی", detail: base.absoluteString)
                    }
                    .font(.caption.weight(.semibold))
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
            Text("پروفایل در لحظه از روی دادهٔ اپراتورها ساخته می‌شود و بدون اینترنت، مستقیم از خود گوشی به Safari تحویل داده می‌شود. وقتی Safari باز می‌شود، اپ چند ده ثانیه در پس‌زمینه زنده می‌ماند تا پاسخ برسد.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card()
    }

    private var checklistCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(text: "چرا پروفایل گاهی نصب نمی‌شود؟", icon: "exclamationmark.circle")
            bullet("۱) بعد از Allow باید خودت به تنظیمات بروی: Settings → «Profile Downloaded» (بالای صفحه) → Install → رمز گوشی. پروفایل دانلودشده بعد از ۸ دقیقه خودکار پاک می‌شود و فقط یکی همزمان منتظر نصب می‌ماند؛ دانلود دومی، اولی را جایگزین می‌کند.")
            bullet("۲) فقط Safari پروفایل را به Settings تحویل می‌دهد. اگر مرورگر پیش‌فرض گوشی Chrome، Firefox یا مرورگر دیگری باشد، فایل فقط در «فایل‌ها» دانلود می‌شود و در تنظیمات ظاهر نمی‌شود؛ یا Safari را پیش‌فرض کن یا دکمهٔ «ذخیره / اشتراک فایل .mobileconfig» را بزن و فایل را از اپ «فایل‌ها» باز کن.")
            bullet("۳) فقط یک پروفایل سلولار (APN) همزمان قابل نصب است. اگر پروفایل آنتن/APN قدیمی داری، اول از Settings → General → VPN & Device Management حذفش کن (در iOS 27: VPN, DNS & Device Management).")
            bullet("۴) اگر Stolen Device Protection روشن است و بیرون از مکان آشنا هستی، نصب پروفایل تا خاموش‌کردن موقت آن ممکن نیست (Settings → Face ID & Passcode → Stolen Device Protection).")
            bullet("۵) Lockdown Mode نصب هر پروفایلی را می‌بندد (Settings → Privacy & Security → Lockdown Mode). گوشی باید رمز داشته باشد و هنگام نصب قفل نباشد.")
        }
        .card()
    }

    private func bullet(_ text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Carrier card

    private func carrierCard(_ carrier: CarrierProfile) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(carrier.accent.opacity(0.16))
                        .frame(width: 46, height: 46)
                    Image(systemName: carrier.icon)
                        .foregroundStyle(carrier.accent)
                        .font(.system(size: 20, weight: .semibold))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(carrier.faName)
                        .font(.headline)
                    Text(carrier.enName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 3) {
                    Badge(text: "PLMN \(faDigits(carrier.plmn))", color: carrier.accent)
                    if let code = carrier.networkCode {
                        Text(code)
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
            }

            LazyVGrid(columns: [GridItem(.flexible(), alignment: .leading), GridItem(.flexible(), alignment: .leading)], spacing: 8) {
                InfoTile(title: "APN", value: carrier.apnDisplay, tint: carrier.accent)
                InfoTile(title: "پروتکل / احراز هویت", value: "\(carrier.protocolLabel) · \(carrier.auth)", tint: carrier.accent)
                InfoTile(title: "AttachAPN", value: carrier.attachAPN ?? "ندارد", tint: carrier.accent)
                InfoTile(title: "VoLTE", value: carrier.volte ?? "گزارش‌نشده", tint: carrier.volte == nil ? .gray : .green)
                if let bands = carrier.bands {
                    InfoTile(title: "باند LTE", value: bands, tint: carrier.accent)
                }
                if let ims = carrier.imsAPN {
                    InfoTile(title: "IMS APN", value: ims, tint: carrier.accent)
                }
                InfoTile(title: "MCC-MNC", value: "\(faDigits(carrier.mcc))-\(faDigits(carrier.mnc))", tint: carrier.accent)
                InfoTile(title: "شناسهٔ پروفایل", value: carrier.shortUUID, tint: carrier.accent)
            }

            if let extra = carrier.extra {
                Text(extra)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 6) {
                Image(systemName: "checkmark.seal")
                    .font(.caption2)
                    .foregroundStyle(Theme.accent)
                Text("ساخته‌شده توسط آنتن‌یار (AntenHelper) · ir.antenhelper.profile.\(carrier.shortUUID)… · به‌روزرسانی: \(faDigits(carrier.updatedAt))")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }

            if !carrier.sourceList.isEmpty {
                DisclosureGroup("منبع دادهٔ این اپراتور (\(carrier.sourceList.count))") {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(carrier.sourceList, id: \.url) { source in
                            if let link = source.link {
                                Link(destination: link) {
                                    HStack(alignment: .top, spacing: 4) {
                                        Image(systemName: "link")
                                            .font(.caption2)
                                        Text(source.title)
                                            .font(.caption2)
                                            .multilineTextAlignment(.leading)
                                    }
                                    .foregroundStyle(Theme.accentAlt)
                                }
                            }
                        }
                    }
                    .padding(.top, 6)
                }
                .font(.caption.weight(.semibold))
            }

            Button {
                install(carrier)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.down.doc.fill")
                    Text("نصب پروفایل \(carrier.faName)")
                        .fontWeight(.semibold)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.left")
                        .font(.caption.weight(.bold))
                        .opacity(0.8)
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity)
                .foregroundStyle(.white)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(carrier.accent)
                )
            }
            .accessibilityLabel("نصب پروفایل \(carrier.faName)")

            Button {
                saveToFiles(carrier)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "folder.badge.plus")
                    Text("ذخیره / اشتراک فایل .mobileconfig")
                        .fontWeight(.semibold)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity)
                .font(.footnote)
                .foregroundStyle(carrier.accent)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(carrier.accent.opacity(0.12))
                )
            }
            .accessibilityLabel("ذخیره یا اشتراک فایل پروفایل \(carrier.faName)")
        }
        .card()
    }

    // MARK: - Other networks (no profile generated)

    private var otherNetworksCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showOtherNetworks.toggle()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "tablecells.fill")
                        .foregroundStyle(Theme.accent)
                    Text("اپراتورهای دیگر MCC 432 (بدون پروفایل)")
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Spacer(minLength: 0)
                    Image(systemName: showOtherNetworks ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)

            Text("این شبکه‌ها با MCC 432 دیده شدند ولی APN عمومی‌شان با منبع معتبر تأیید نشد؛ برایشان پروفایل نصب‌شدنی ساخته نمی‌شود تا APN حدسی روی گوشی ننشیند.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            if showOtherNetworks {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(CarrierCatalog.otherNetworks) { network in
                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 6) {
                                Text(network.faName)
                                    .font(.footnote.weight(.semibold))
                                Text("PLMN \(faDigits(network.plmn))")
                                    .font(.caption2.monospacedDigit())
                                    .foregroundStyle(.secondary)
                                if let kind = network.kind {
                                    Text(kind)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            if let hosted = network.hostedOn {
                                Text("بستر: \(hosted)")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            if let note = network.note {
                                Text(note)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            ForEach(network.sourceList, id: \.url) { source in
                                if let link = source.link {
                                    Link(source.title, destination: link)
                                        .font(.caption2)
                                        .foregroundStyle(Theme.accentAlt)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color(.tertiarySystemGroupedBackground))
                        )
                    }
                }
                .padding(.top, 4)
            }
        }
        .card()
    }

    // MARK: - Data source note

    private var sourceNote: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("سازندهٔ پروفایل‌ها و منبع داده", systemImage: "checkmark.seal.fill")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.accent)
            Text("هر پروفایل در لحظه با پروفایل‌ساز اختصاصی خود آنتن‌یار (ProfileBuilder) از روی Resources/Carriers.json ساخته می‌شود: PayloadType رسمی com.apple.cellular، سازندهٔ AntenHelper، شناسهٔ ir.antenhelper.profile.<UUID>. هیچ فایل .mobileconfig آماده‌ای در اپ نیست و هیچ پروفایلی از ریپوی دیگری کپی نشده است. در پروفایل‌ها هیچ VPN یا پروکسی جعلی وجود ندارد.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Text("دادهٔ زندهٔ اپراتورها: \(CarrierCatalog.updatedAtFa) — \(CarrierCatalog.region). منابع: سایت رسمی اپراتورها، ویکی‌پدیا (فهرست MCC/MNC، به‌روزرسانی دسامبر ۲۰۲۶)، MCC-MNC.org و گزارش‌های میدانی ۱۴۰۵. نصب دستی پیلود سلولار روی آیفون بدون MDM مجاز است (سند اپل: Allow manual install: iOS) اما فقط یک پیلود سلولار همزمان نصب می‌شود.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            DisclosureGroup("فهرست کامل منابع (\(CarrierCatalog.allSources.count))") {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(CarrierCatalog.allSources, id: \.url) { source in
                        if let link = source.link {
                            Link(destination: link) {
                                HStack(alignment: .top, spacing: 4) {
                                    Image(systemName: "link")
                                        .font(.caption2)
                                    Text(source.title)
                                        .font(.caption2)
                                        .multilineTextAlignment(.leading)
                                }
                                .foregroundStyle(Theme.accentAlt)
                            }
                        }
                    }
                }
                .padding(.top, 6)
            }
            .font(.caption.weight(.semibold))
        }
        .card()
    }

    // MARK: - Install flow

    private func install(_ carrier: CarrierProfile) {
        // اپ بعد از باز شدن Safari به پس‌زمینه می‌رود؛ این task سرور محلی را زنده نگه می‌دارد
        server.beginBackgroundKeepAlive(seconds: 30)
        server.start()
        Task { @MainActor in
            guard let url = await server.waitForURL(for: carrier, timeout: 2.5) else {
                alertMessage = "سرور محلی روی 127.0.0.1 بالا نیامد. یک بار دیگر امتحان کن یا در بالای همین تب وضعیت سرور را چک کن."
                return
            }
            history.add(
                .profile,
                title: "باز کردن پروفایل \(carrier.faName)",
                detail: "آدرس محلی: \(url.absoluteString) — ساخته‌شده توسط آنتن‌یار"
            )
            openURL(url)
            activeSheet = .guide(carrier)
        }
    }

    private func saveToFiles(_ carrier: CarrierProfile) {
        guard let url = ProfileBuilder.exportFile(for: carrier) else {
            alertMessage = "ذخیرهٔ فایل پروفایل در پوشهٔ Documents ناموفق بود."
            return
        }
        history.add(
            .profile,
            title: "ذخیرهٔ فایل پروفایل \(carrier.faName)",
            detail: "فایل: \(url.lastPathComponent) — از اپ فایل‌ها باز کن یا به AirDrop بده"
        )
        activeSheet = .share(url)
    }

    // MARK: - Guide sheet

    private func guideSheet(for carrier: CarrierProfile) -> some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Label(
                        "پروفایل \(carrier.faName) — APN \(carrier.apn)",
                        systemImage: "doc.badge.plus"
                    )
                    .font(.headline)
                    .padding(.vertical, 4)

                    StepRow(
                        number: 1,
                        title: "تأیید در Safari",
                        detail: "در Safari پیام «This website is trying to download a configuration profile» را با «Allow» بزن. فقط Safari پروفایل را به Settings تحویل می‌دهد؛ اگر مرورگر پیش‌فرض گوشی Chrome/Firefox یا مرورگر دیگری باشد، فایل فقط در «فایل‌ها» دانلود می‌شود و نصب نمی‌شود.",
                        icon: "safari.fill"
                    )
                    StepRow(
                        number: 2,
                        title: "رفتن به «Profile Downloaded»",
                        detail: "تنظیمات (Settings) را باز کن؛ بالای صفحه «Profile Downloaded» (پروفایل دانلودشده) دیده می‌شود. اگر نبود: Settings → General → VPN & Device Management (در iOS 27: VPN, DNS & Device Management).",
                        icon: "gear"
                    )
                    StepRow(
                        number: 3,
                        title: "نصب پروفایل آنتن‌یار",
                        detail: "Install را بزن، رمز گوشی را وارد کن و Install را دوباره تأیید کن. نام سازنده باید AntenHelper و نام پروفایل «آنتن‌یار — \(carrier.faName)» باشد.",
                        icon: "checkmark.seal"
                    )
                    StepRow(
                        number: 4,
                        title: "ظرف ۸ دقیقه، یکی در هر زمان",
                        detail: "پروفایل دانلودشده بعد از ۸ دقیقه خودکار پاک می‌شود و فقط یک پروفایل همزمان منتظر نصب می‌ماند؛ هر بار فقط یک اپراتور را دانلود و نصب کن. فقط یک پیلود سلولار همزمان نصب می‌شود، پس اگر پروفایل آنتن/APN قدیمی داری اول حذفش کن.",
                        icon: "timer"
                    )
                    StepRow(
                        number: 5,
                        title: "تست در آنتن‌یار",
                        detail: "به تب «وضعیت» برگرد و دکمهٔ «تست و دیباگ الان» را بزن.",
                        icon: "waveform.path.ecg"
                    )

                    Divider()

                    Text("اگر «Profile Downloaded» را ندیدی: ۱) مطمئن شو Safari پیش‌فرض است و لینک را دوباره باز کن؛ ۲) اگر پروفایل قبلی دانلود شده بود (بیش از ۸ دقیقه) دوباره دانلود کن؛ ۳) پروفایل سلولار قدیمی را حذف کن؛ ۴) Lockdown Mode و Stolen Device Protection را بررسی کن؛ ۵) در صورت نیاز دکمهٔ «ذخیره / اشتراک فایل .mobileconfig» را بزن و فایل را از اپ «فایل‌ها» باز کن.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    if let url = server.url(for: carrier) {
                        Button {
                            UIPasteboard.general.string = url.absoluteString
                        } label: {
                            Label("کپی لینک محلی (برای چسباندن در Safari)", systemImage: "doc.on.doc")
                                .font(.footnote.weight(.semibold))
                        }
                        .buttonStyle(.bordered)
                    }

                    Button {
                        if let settings = URL(string: UIApplication.openSettingsURLString) {
                            openURL(settings)
                        }
                    } label: {
                        Label("باز کردن تنظیمات", systemImage: "gearshape")
                            .font(.footnote.weight(.semibold))
                    }
                    .buttonStyle(.bordered)
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("راهنمای نصب پروفایل")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("بستن") {
                        activeSheet = nil
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

/// Share Sheet برای ذخیرهٔ فایل .mobileconfig در «فایل‌ها»، AirDrop یا ارسال به برنامه‌های دیگر
private struct ShareSheetView: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
