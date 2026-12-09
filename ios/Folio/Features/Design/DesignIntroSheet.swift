import SwiftUI

/// Shown once to people who used Folio before the new looks arrived (Batch P): what changed,
/// that nothing in their diary moves, and the three designs to pick from. Choosing applies
/// at once behind the sheet.
struct DesignIntroSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(AppDesign.key) private var design: AppDesign = .classic

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.l) {
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text("Folio has two new looks")
                            .folioFont(.title1)
                            .foregroundStyle(.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text("Try Daylight or Atlas — or keep Classic. Your pages, photos, tasks and sync stay exactly as they are; only how they're shown changes. Switch any time in Profile → Appearance → Design.")
                            .folioFont(.callout)
                            .foregroundStyle(.inkSecondary)
                    }
                    DesignPickerList(selection: $design)
                }
                .padding(Spacing.sideMargin)
            }
            .safeAreaInset(edge: .bottom) {
                Button { dismiss() } label: {
                    Text("Use \(design.name)").frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.glassProminent)
                .tint(.accentStrong)
                .padding(.horizontal, Spacing.xxl)
                .padding(.vertical, Spacing.s)
            }
            .background { AuraBackground() }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Later", role: .cancel) { dismiss() }
                }
            }
        }
        .onAppear { DesignUsage().markIntroSeen(now: AppClock.now) }
    }
}
