import SwiftUI

/// Step 4 (Batch P): pick a design. Each card says what it's for and who will like it, and the
/// one that matches "What will you keep here?" is suggested. Applied live; Profile → Appearance
/// → Design changes it any time, and the diary is the same in every design.
struct OnboardingDesignStep: View {
    let onContinue: () -> Void

    @Environment(OnboardingModel.self) private var model
    @AppStorage(AppDesign.key) private var design: AppDesign = .classic
    @State private var didSuggest = false

    var body: some View {
        let suggested = DesignRecommendation.suggest(for: model.uses)
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: Spacing.l) {
                    OnboardingHeading(title: "Pick your look",
                                      subtitle: "Three ways to see the same diary. What matters most to you?")
                        .padding(.top, Spacing.m)
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        guide("Planning your days?", "Daylight puts each day's pages, to-dos and events under the month.")
                        guide("Looking back at memories?", "Atlas turns every day into a photo and every month into an album.")
                        guide("Mostly writing?", "Classic is the original Folio: a calm month with your pages under each day.")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Spacing.m)
                    .folioGlass(in: .rect(cornerRadius: Radius.card))
                    if let suggested {
                        Text(DesignRecommendation.reason(for: suggested))
                            .folioFont(.callout)
                            .foregroundStyle(.accentText)
                            .multilineTextAlignment(.center)
                    }
                    DesignPickerList(selection: $design, suggested: suggested)
                    Text("Your pages, photos and tasks are the same in every design. Switch any time in Profile → Appearance → Design.")
                        .font(.footnote)
                        .foregroundStyle(.inkSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, Spacing.sideMargin)
                .padding(.bottom, Spacing.l)
            }
            OnboardingPrimaryButton(title: "Continue with \(design.name)", action: onContinue)
                .padding(.horizontal, Spacing.xxl)
                .padding(.vertical, Spacing.m)
        }
        .onAppear {
            // Start on the suggestion once; after that the person's own tap wins.
            guard !didSuggest else { return }
            didSuggest = true
            if let suggested, UserDefaults.standard.string(forKey: AppDesign.key) == nil { design = suggested }
        }
    }

    private func guide(_ question: LocalizedStringKey, _ answer: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(question).folioFont(.headline).foregroundStyle(.ink)
            Text(answer).folioFont(.callout).foregroundStyle(.inkSecondary)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
