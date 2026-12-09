import SwiftUI

/// Profile → Appearance → Design (Batch P): the three looks with what each is for, and a way
/// to tell us which one you prefer. Device-only: the web and other devices keep their own.
struct DesignSettingsView: View {
    @AppStorage(AppDesign.key) private var design: AppDesign = .classic
    @State private var showsFeedback = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                Text("Three ways to see the same diary. Your pages, photos, tasks and sync don't change when you switch — only how they're shown.")
                    .folioFont(.callout)
                    .foregroundStyle(.inkSecondary)
                DesignPickerList(selection: $design)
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
}
