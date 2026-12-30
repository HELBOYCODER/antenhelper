import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var monitor: NetworkMonitor
    @EnvironmentObject private var history: HistoryStore
    @EnvironmentObject private var notifications: NotificationManager

    @State private var report: DiagnosticReport?
    @State private var isRunning = false
    @State private var showAbout = false
    @State private var showCarrierTable = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    statusHero
                    diagnosticsCard
                    if let report {
                        verdictCard(report)
                        resultsSection(report)
                    }
                    carrierTableCard
                    recentEventsCard
                    footerNote
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("آنتن‌یار")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAbout = true
                    } label: {
                        Image(systemName: "info.circle")
                    }
                    .accessibilityLabel("درباره و محدودیت‌ها")
                }
            }
            .sheet(isPresented: $showAbout) {
                AboutView()
            }
        }
    }

    // MARK: - Status hero

    private var heroIcon: String {
        if !monitor.isKnown { return "dot.radiowaves.left.and.right" }
        if !monitor.isConnected { return "wifi.slash" }
        if monitor.isCellular { return "antenna.radiowaves.left.and.right" }
        if monitor.isWiFi { return "wifi" }
        return "network"
    }

    private var heroTitle: String {
        if !monitor.isKnown { return "در حال بررسی…" }
        return monitor.isConnected ? "متصل" : "بدون اینترنت"
    }

    private var heroGradient: [Color] {
        if !monitor.isKnown { return [Color.gray, Color.gray.opacity(0.7)] }
        if !monitor.isConnected { return [Theme.danger, Theme.warning] }
        return [Theme.accent, Theme.accentAlt]
    }

    private var statusHero: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: heroIcon)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 54, height: 54)
                    .background(Circle().fill(Color.white.opacity(0.18)))

                VStack(alignment: .leading, spacing: 2) {
                    Text(heroTitle)
                        .font(.system(size: 25, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text(monitor.interfaceSummary)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.92))
                }
                Spacer(minLength: 0)
            }

            HStack(spacing: 10) {
                heroTile(title: "فناوری شبکهٔ رادیویی", value: monitor.radioTechnology, icon: "cellularbars")
                heroTile(title: "آخرین بررسی", value: HistoryFormatter.timeOnly.string(from: monitor.lastUpdate), icon: "clock")
            }

            if monitor.isExpensive || monitor.isConstrained || !monitor.simCarriers.isEmpty {
                HStack(spacing: 6) {
                    if monitor.isExpensive {
                        heroChip("شبکهٔ هزینه‌بر")
                    }
                    if monitor.isConstrained {
                        heroChip("حالت کم‌مصرف (Low Data)")
                    }
                    if !monitor.simCarriers.isEmpty {
                        heroChip("سیم‌کارت: \(monitor.simCarriers.joined(separator: " ، "))")
                    }
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(LinearGradient(colors: heroGradient, startPoint: .topLeading, endPoint: .bottomTrailing))
        )
        .shadow(color: heroGradient[0].opacity(0.30), radius: 12, x: 0, y: 6)
    }

    private func heroTile(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon).font(.caption2)
                Text(title).font(.caption2)
            }
            .foregroundStyle(.white.opacity(0.85))
            Text(value)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.white.opacity(0.14)))
    }

    private func heroChip(_ text: String) -> some View {
        Text(text)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Capsule().fill(Color.white.opacity(0.20)))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }

    // MARK: - Diagnostics

    private var diagnosticsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(text: "دیباگ هوشمند آنتن و اینترنت", icon: "stethoscope")
            Text("هم‌زمان شبکهٔ داخلی ایران (دیجی‌کالا و آپارات)، مسیر بین‌الملل (Apple، Google، Cloudflare 1.1.1.1) و DNS تست می‌شود تا معلوم شود مشکل از خود آنتن است یا از مسیر بین‌الملل/DNS.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                runDiagnostics()
            } label: {
                HStack(spacing: 8) {
                    if isRunning {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: "play.circle.fill")
                    }
                    Text(isRunning ? "در حال تست…" : "تست و دیباگ الان")
                        .fontWeight(.semibold)
                    Spacer(minLength: 0)
                    if let report {
                        Text(HistoryFormatter.timeOnly.string(from: report.date))
                            .font(.caption2)
                            .opacity(0.85)
                    }
                }
                .padding(.vertical, 13)
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity)
                .foregroundStyle(.white)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.accent))
            }
            .disabled(isRunning)
            .accessibilityLabel("تست و دیباگ الان")
        }
        .card()
    }

    private func runDiagnostics() {
        guard !isRunning else { return }
        isRunning = true
        Task {
            let newReport = await Task.detached(priority: .userInitiated) {
                await NetworkDiagnostics.runAll()
            }.value
            await MainActor.run {
                report = newReport
                isRunning = false
                history.add(.diagnostic, title: "دیباگ کامل شبکه", detail: newReport.summary)
                switch newReport.verdict {
                case .allDown:
                    notifications.notify(
                        title: "📡 دیتا/آنتن قطع است",
                        body: "گام‌های ریکاوری LTE و حالت هواپیما را بزن."
                    )
                case .domesticOnly:
                    notifications.notify(
                        title: "🇮🇷 شبکهٔ ملی وصل است",
                        body: "مشکل از مسیر بین‌الملل/DNS است؛ نیازی به دستکاری آنتن نیست."
                    )
                case .allHealthy:
                    notifications.notify(
                        title: "✅ آنتن و اینترنت سالم است",
                        body: "هم شبکهٔ داخلی و هم مسیر بین‌الملل جواب دادند."
                    )
                default:
                    break
                }
            }
        }
    }

    private func verdictCard(_ report: DiagnosticReport) -> some View {
        let verdict = report.verdict
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: verdict.icon)
                    .font(.title2)
                    .foregroundStyle(.white)
                VStack(alignment: .leading, spacing: 3) {
                    Text(verdict.title)
                        .font(.headline)
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(verdict.message)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.95))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 6) {
                countChip(
                    text: "داخلی \(faDigits(report.domesticPassed))/\(faDigits(report.domesticTotal))",
                    ok: report.domesticOK
                )
                countChip(
                    text: "بین‌الملل \(faDigits(report.internationalPassed))/\(faDigits(report.internationalTotal))",
                    ok: report.internationalOK
                )
                countChip(
                    text: "DNS \(faDigits(report.dnsPassed))/\(faDigits(report.dnsTotal))",
                    ok: report.dnsTotal > 0 && report.dnsPassed == report.dnsTotal
                )
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(LinearGradient(
                    colors: [verdict.color, verdict.color.opacity(0.72)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
        )
    }

    private func countChip(text: String, ok: Bool) -> some View {
        HStack(spacing: 3) {
            Image(systemName: ok ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.caption2)
            Text(text)
                .font(.caption2.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 5)
        .background(Capsule().fill(Color.white.opacity(0.18)))
        .foregroundStyle(.white)
    }

    private func resultsSection(_ report: DiagnosticReport) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            groupBlock(title: "شبکهٔ داخلی ایران", icon: "building.2.fill", results: report.domesticResults)
            groupBlock(title: "اینترنت بین‌الملل", icon: "globe", results: report.internationalResults)
            groupBlock(title: "تفکیک DNS", icon: "magnifyingglass", results: report.dnsResults)
        }
        .card()
    }

    @ViewBuilder
    private func groupBlock(title: String, icon: String, results: [DiagnosticResult]) -> some View {
        if !results.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: icon)
                        .font(.caption)
                        .foregroundStyle(Theme.accent)
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                }
                ForEach(results) { result in
                    resultRow(result)
                }
            }
        }
    }

    private func resultRow(_ result: DiagnosticResult) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: result.ok ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(result.ok ? Color.green : Color.red)
                .font(.system(size: 18, weight: .semibold))
            VStack(alignment: .leading, spacing: 2) {
                Text(result.target)
                    .font(.footnote.weight(.semibold))
                Text(result.detail)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 6)
            Text("\(faDigits(result.latencyMs)) ms")
                .font(.caption2.monospacedDigit())
                .foregroundStyle(.secondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(Capsule().fill(Color(.tertiarySystemFill)))
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color(.tertiarySystemGroupedBackground)))
    }

    // MARK: - Live Iran carrier table (MCC 432)

    private var carrierTableCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showCarrierTable.toggle()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "tablecells.fill")
                        .foregroundStyle(Theme.accent)
                    Text("جدول زندهٔ اپراتورهای ایران (MCC 432)")
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Spacer(minLength: 0)
                    Image(systemName: showCarrierTable ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)

            if !monitor.simCarriers.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "simcard.fill")
                        .foregroundStyle(Theme.accent)
                    Text("سیم‌کارت شناسایی‌شده: \(monitor.simCarriers.joined(separator: " ، "))")
                        .font(.footnote.weight(.semibold))
                }
            } else {
                Text("iOS ممکن است نام اپراتور را برنگرداند؛ این جدول مرجع داده‌های زندهٔ آذر/دی ۱۴۰۵ است.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            if showCarrierTable {
                VStack(spacing: 10) {
                    ForEach(CarrierCatalog.all) { carrier in
                        HStack(alignment: .top, spacing: 10) {
                            Circle()
                                .fill(carrier.accent)
                                .frame(width: 10, height: 10)
                                .padding(.top, 5)
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text(carrier.faName)
                                        .font(.footnote.weight(.semibold))
                                    Text("PLMN \(faDigits(carrier.plmn))")
                                        .font(.caption2.monospacedDigit())
                                        .foregroundStyle(.secondary)
                                    if let code = carrier.networkCode {
                                        Text(code)
                                            .font(.caption2.monospacedDigit())
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Text("APN: \(carrier.apnDisplay) · \(carrier.extra ?? carrier.protocolLabel)")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                if let volte = carrier.volte {
                                    Text("VoLTE: \(volte)")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(.green)
                                }
                                if let bands = carrier.bands {
                                    Text("باند LTE: \(bands)")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                                if let ims = carrier.ims {
                                    Text("IMS: \(ims)")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Spacer(minLength: 0)
                        }
                    }
                }
                .padding(.top, 4)
            }
        }
        .card()
    }

    // MARK: - Recent events & footer

    private var recentEventsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(text: "آخرین رویدادها", icon: "clock.arrow.circlepath")
            if history.events.isEmpty {
                Text("هنوز رویدادی ثبت نشده. تغییر شبکه، قطعی و نتیجهٔ دیباگ‌ها این‌جا ثبت می‌شود.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(history.events.prefix(3))) { event in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: event.kind.icon)
                            .font(.caption)
                            .foregroundStyle(event.kind.color)
                            .frame(width: 24, height: 24)
                            .background(Circle().fill(event.kind.color.opacity(0.15)))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(event.title)
                                .font(.footnote.weight(.semibold))
                            if !event.detail.isEmpty {
                                Text(event.detail)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                            }
                            Text(HistoryFormatter.dateTime.string(from: event.date))
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                        Spacer(minLength: 0)
                    }
                }
            }
        }
        .card()
    }

    private var footerNote: some View {
        Text("پروفایل‌ها را خود آنتن‌یار از دادهٔ زندهٔ اپراتورها (Carriers.json) می‌سازد. نصب پروفایل و هر تغییر تنظیمات شبکه فقط با تأیید خودت در iOS انجام می‌شود.")
            .font(.caption2)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 4)
    }
}
