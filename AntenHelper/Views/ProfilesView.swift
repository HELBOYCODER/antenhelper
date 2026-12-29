import SwiftUI
import UIKit

struct ProfilesView: View {
    @EnvironmentObject private var server: ProfileServer
    @EnvironmentObject private var history: HistoryStore
    @Environment(\.openURL) private var openURL

    @State private var selectedCarrier: CarrierProfile?
    @State private var showGuide = false
    @State private var alertMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    serverCard
                    ForEach(CarrierCatalog.all) { carrier in
                        carrierCard(carrier)
                    }
                    sourceNote
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("پروفایل‌های اپراتور")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showGuide) {
                guideSheet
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

    // MARK: - Local server card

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
            Text("پروفایل بدون اینترنت و بدون سرور خارجی، مستقیم از خود گوشی به Safari تحویل داده می‌شود.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card()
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
                InfoTile(
                    title: "AttachAPN",
                    value: carrier.attachAPN ?? "ندارد",
                    tint: carrier.accent
                )
                InfoTile(
                    title: "VoLTE",
                    value: carrier.volte ?? "گزارش‌نشده",
                    tint: carrier.volte == nil ? .gray : .green
                )
                if let bands = carrier.bands {
                    InfoTile(title: "باند LTE", value: bands, tint: carrier.accent)
                }
                if let ims = carrier.ims {
                    InfoTile(title: "IMS", value: ims, tint: carrier.accent)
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
        }
        .card()
    }

    private var sourceNote: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("منبع پروفایل‌ها", systemImage: "checkmark.seal.fill")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.accent)
            Text("هر ۶ فایل .mobileconfig عیناً از مخزن AmyraxVPN-Main/anten (iRegister 1.1) گرفته شده‌اند و فقط کلید رسمی com.apple.cellular دارند؛ هیچ VPN یا پروکسی جعلی در آن‌ها نیست. مقادیر APN پیش‌فرض جامعه است و نتیجه روی هر سیم‌کارت باید با تست واقعی بررسی شود.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card()
    }

    // MARK: - Install flow

    private func install(_ carrier: CarrierProfile) {
        server.start()
        Task { @MainActor in
            guard let url = await server.waitForURL(for: carrier, timeout: 2.5) else {
                alertMessage = "سرور محلی روی 127.0.0.1 بالا نیامد. یک بار دیگر امتحان کن یا در تب «وضعیت» سرور را چک کن."
                return
            }
            selectedCarrier = carrier
            history.add(
                .profile,
                title: "باز کردن پروفایل \(carrier.faName)",
                detail: "آدرس محلی: \(url.absoluteString) — در Safari باز شد"
            )
            openURL(url)
            showGuide = true
        }
    }

    // MARK: - Guide sheet

    private var guideSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if let selectedCarrier {
                        Label(
                            "پروفایل \(selectedCarrier.faName) — APN \(selectedCarrier.apn)",
                            systemImage: "doc.badge.plus"
                        )
                        .font(.headline)
                        .padding(.vertical, 4)
                    }

                    StepRow(
                        number: 1,
                        title: "تأیید دانلود در Safari",
                        detail: "در Safari پیام «This website is trying to download a configuration profile» را با «Allow» تأیید کن.",
                        icon: "safari.fill"
                    )
                    StepRow(
                        number: 2,
                        title: "باز کردن بخش Profile Downloaded",
                        detail: "به Settings → Profile Downloaded (یا Settings → General → VPN & Device Management) برو.",
                        icon: "gear"
                    )
                    StepRow(
                        number: 3,
                        title: "نصب پروفایل «آنتن»",
                        detail: "روی پروفایل «آنتن» بزن و Install را دو بار تأیید کن؛ رمز گوشی را وارد کن.",
                        icon: "checkmark.seal"
                    )
                    StepRow(
                        number: 4,
                        title: "تست در آنتن‌یار",
                        detail: "به تب «وضعیت» برگرد و دکمهٔ «تست و دیباگ الان» را بزن.",
                        icon: "waveform.path.ecg"
                    )

                    Divider()

                    Text("نکته: قبل از نصب پروفایل تازه، اگر پروفایل خراب قبلی روی گوشی هست، از Settings → General → VPN & Device Management حذفش کن.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    Text("اگر Safari صفحهٔ پروفایل را باز نکرد، مطمئن شو سرور محلی در بالای تب «پروفایل‌ها» فعال است.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("راهنمای نصب پروفایل")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("بستن") {
                        showGuide = false
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
