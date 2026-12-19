import SwiftUI

/// Profile → Design (Batch P): the three looks side by side as small iPhones showing your own
/// photos, what the chosen one is for, Atlas's day number, and a way to tell us which you
/// prefer. Tapping a phone applies it at once, here and, through the account, on the web and other devices.
struct DesignSettingsView: View {
    @AppStorage(AppDesign.key) private var design: AppDesign = .classic
    @State private var showsFeedback = false
    @Environment(DiaryStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Left to right as they are introduced: the original first, then the new looks.
    private let order: [AppDesign] = [.classic, .daylight, .atlas]

    var body: some View {
        let photoIDs = store.recentPhotoIDs(limit: 12)
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                Text("Three ways to see the same diary. Tap one to switch.")
                    .folioFont(.callout)
                    .foregroundStyle(.inkSecondary)
                HStack(alignment: .top, spacing: Spacing.s) {
                    ForEach(order) { option in
                        DesignChoiceButton(design: option, photoIDs: photoIDs, isSelected: design == option) {
                            choose(option)
                        }
                    }
                }
                .sensoryFeedback(.selection, trigger: design)
                DesignDetailCard(design: design)
                    .id(design)
                    .transition(.opacity.combined(with: .scale(scale: 0.98, anchor: .top)))
                if design == .atlas {
                    DesignDayCountCard()
                        .transition(.opacity)
                }
                sameDiary
                Button { showsFeedback = true } label: {
                    Label("Tell us which you prefer", systemImage: "envelope")
                        .frame(maxWidth: .infinity, minHeight: Spacing.minHitTarget)
                }
                .buttonStyle(.glass)
                .accessibilityIdentifier("design.feedback")
            }
            .padding(Spacing.sideMargin)
            .readableWidth(760)
        }
        .background { AuraBackground() }
        .navigationTitle("Design")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showsFeedback) { DesignFeedbackSheet() }
    }

    /// The promise that matters most when switching: nothing in the diary moves.
    private var sameDiary: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text("Same diary in every design").font(.subheadline.weight(.semibold)).foregroundStyle(.ink)
                Text("Your pages, photos, tasks and sync don't change when you switch. This choice is for this iPhone; the web app and your other devices keep their own.")
                    .font(.footnote)
                    .foregroundStyle(.inkSecondary)
            }
        } icon: {
            Image(systemName: "lock.shield.fill").font(.title3).foregroundStyle(.accent)
        }
        .padding(Spacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .folioGlass(in: .rect(cornerRadius: Radius.card))
        .accessibilityElement(children: .combine)
    }

    private func choose(_ option: AppDesign) {
        guard option != design else { return }
        withAnimation(FolioMotion.standard(reduceMotion: reduceMotion)) { design = option }
    }
}
