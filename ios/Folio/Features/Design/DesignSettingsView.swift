import SwiftUI

/// Profile → Appearance → Design (Batch P): the three looks with what each is for, and a way
/// to tell us which one you prefer. Device-only: the web and other devices keep their own.
struct DesignSettingsView: View {
    @AppStorage(AppDesign.key) private var design: AppDesign = .classic
    @AppStorage(TonightDayCount.key) private var dayCount: TonightDayCount = .year
    @State private var showsFeedback = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                Text("Three ways to see the same diary. Your pages, photos, tasks and sync don't change when you switch — only how they're shown.")
                    .folioFont(.callout)
                    .foregroundStyle(.inkSecondary)
                DesignPickerList(selection: $design)
                if design == .atlas { dayCountChoice }
                Button { showsFeedback = true } label: {
                    Label("Tell us which you prefer", systemImage: "envelope")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.glass)
                .accessibilityIdentifier("design.feedback")
                Text("This choice is for this iPhone. The web app and your other devices keep their own.")
                    .font(.footnote)
                    .foregroundStyle(.inkSecondary)
            }
            .padding(Spacing.sideMargin)
            .readableWidth(760)
        }
        .background { AuraBackground() }
        .navigationTitle("Design")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showsFeedback) { DesignFeedbackSheet() }
    }

    /// Atlas's Tonight shows "Day N": of the year, or with Folio (owner, Batch P).
    private var dayCountChoice: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("Day number on Tonight").folioFont(.headline).foregroundStyle(.ink)
            Picker("Day number on Tonight", selection: $dayCount) {
                ForEach(TonightDayCount.allCases) { option in
                    Text(option.title).tag(option)
                }
            }
            .pickerStyle(.segmented)
            .accessibilityIdentifier("design.dayCount")
            Text(dayCount.detail).font(.footnote).foregroundStyle(.inkSecondary)
        }
        .padding(Spacing.m)
        .folioGlass(in: .rect(cornerRadius: Radius.card))
    }
}
