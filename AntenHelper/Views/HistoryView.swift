import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var history: HistoryStore
    @State private var filter: HistoryKind?
    @State private var showClearConfirm = false

    private var filtered: [HistoryEvent] {
        history.events(kind: filter)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                filterBar
                if filtered.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(filtered) { event in
                            eventRow(event)
                                .listRowBackground(Color(.secondarySystemGroupedBackground))
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                    .background(Color(.systemGroupedBackground))
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("تاریخچه")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    ShareLink(item: history.exportText()) {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .disabled(history.events.isEmpty)
                    .accessibilityLabel("اشتراک‌گذاری گزارش تاریخچه")
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(role: .destructive) {
                        showClearConfirm = true
                    } label: {
                        Image(systemName: "trash")
                    }
                    .disabled(history.events.isEmpty)
                    .accessibilityLabel("پاک کردن تاریخچه")
                }
            }
            .confirmationDialog("پاک کردن همهٔ تاریخچه؟", isPresented: $showClearConfirm, titleVisibility: .visible) {
                Button("پاک کن", role: .destructive) {
                    history.clear()
                    filter = nil
                }
                Button("انصراف", role: .cancel) { }
            } message: {
                Text("همهٔ رویدادها، دیباگ‌ها و گزارش‌ها از این گوشی حذف می‌شوند.")
            }
        }
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(title: "همه", count: history.events.count, kind: nil)
                ForEach(HistoryKind.allCases) { kind in
                    let count = history.count(for: kind)
                    if count > 0 {
                        filterChip(title: kind.label, count: count, kind: kind)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
    }

    private func filterChip(title: String, count: Int, kind: HistoryKind?) -> some View {
        let isSelected = filter == kind
        return Button {
            filter = kind
        } label: {
            HStack(spacing: 4) {
                Text(title)
                    .font(.caption.weight(.semibold))
                Text(faDigits(count))
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 5)
                    .padding(.vertical, 1)
                    .background(Capsule().fill(isSelected ? Color.white.opacity(0.25) : Color(.tertiarySystemFill)))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .foregroundStyle(isSelected ? Color.white : Color.primary)
            .background(Capsule().fill(isSelected ? Theme.accent : Color(.secondarySystemGroupedBackground)))
            .overlay(
                Capsule().strokeBorder(Color.primary.opacity(isSelected ? 0.0 : 0.08), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Spacer(minLength: 40)
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 42, weight: .regular))
                .foregroundStyle(.secondary)
            Text("هنوز رویدادی ثبت نشده")
                .font(.headline)
            Text("قطعی‌ها، بازیابی‌ها، تغییر رابط شبکه، نتیجهٔ دیباگ‌ها و باز کردن پروفایل‌ها این‌جا ثبت می‌شود.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func eventRow(_ event: HistoryEvent) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: event.kind.icon)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(event.kind.color)
                .frame(width: 32, height: 32)
                .background(Circle().fill(event.kind.color.opacity(0.15)))
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(event.title)
                        .font(.footnote.weight(.semibold))
                    Badge(text: event.kind.label, color: event.kind.color)
                }
                if !event.detail.isEmpty {
                    Text(event.detail)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(HistoryFormatter.dateTime.string(from: event.date))
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.tertiary)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
    }
}
