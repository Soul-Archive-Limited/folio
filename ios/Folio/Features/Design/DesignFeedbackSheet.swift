import SwiftUI
import UIKit

/// "Which design do you prefer?" (Batch P): pick one, add a line if you like, and send it by
/// email — you see the whole message in Mail first. Also reachable from Profile → Design.
struct DesignFeedbackSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(ToastCenter.self) private var toasts: ToastCenter?
    @AppStorage(AppDesign.key) private var current: AppDesign = .classic
    @State private var preferred: AppDesign?
    @State private var note = ""
    @State private var copied = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.l) {
                    Text("You've tried Folio's new looks. Which one would you keep?")
                        .folioFont(.callout)
                        .foregroundStyle(.inkSecondary)
                    VStack(spacing: Spacing.xs) {
                        ForEach([AppDesign.daylight, .atlas, .classic]) { design in
                            Button { preferred = design } label: {
                                HStack(spacing: Spacing.s) {
                                    Image(systemName: design.symbol).foregroundStyle(.accent).frame(width: 28)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(design.title).folioFont(.headline).foregroundStyle(.ink)
                                        Text(design.tagline).folioFont(.callout).foregroundStyle(.inkSecondary)
                                    }
                                    Spacer(minLength: 0)
                                    Image(systemName: preferred == design ? "checkmark.circle.fill" : "circle")
                                        .font(.title3)
                                        .foregroundStyle(preferred == design ? AnyShapeStyle(.accent) : AnyShapeStyle(.inkTertiary))
                                }
                                .padding(Spacing.m)
                                .contentShape(.rect(cornerRadius: Radius.card))
                            }
                            .buttonStyle(.pressable)
                            .folioGlass(in: .rect(cornerRadius: Radius.card), behindContent: true)
                            .accessibilityAddTraits(preferred == design ? .isSelected : [])
                        }
                    }
                    TextField("What did you like, or miss? (optional)", text: $note, axis: .vertical)
                        .lineLimit(3...8)
                        .padding(Spacing.m)
                        .folioGlass(in: .rect(cornerRadius: Radius.card))
                    Button(action: send) {
                        Text("Send feedback").frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(.accentStrong)
                    .disabled(preferred == nil)
                    if copied {
                        Text("Mail isn't set up on this iPhone, so your feedback is copied. Paste it in TestFlight's feedback or an email to \(DesignFeedback.address).")
                            .folioFont(.callout)
                            .foregroundStyle(.inkSecondary)
                    }
                    Text("You see the whole email before it's sent. It includes how many days you used each design and Folio's version — nothing from your diary.")
                        .font(.footnote)
                        .foregroundStyle(.inkSecondary)
                }
                .padding(Spacing.sideMargin)
            }
            .background { AuraBackground() }
            .navigationTitle("Which look do you prefer?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Not now", role: .cancel) { dismiss() }
                }
            }
        }
        .onAppear {
            DesignUsage().markFeedbackAsked()
            if preferred == nil, current != .classic { preferred = current }
        }
    }

    private func send() {
        guard let preferred else { return }
        let counts = DesignUsage().dayCounts()
        let version = DesignFeedback.appVersion
        guard let url = DesignFeedback.mailURL(preferred: preferred, note: note, counts: counts, version: version) else { return }
        openURL(url) { accepted in
            if accepted {
                dismiss()
            } else {
                UIPasteboard.general.string = DesignFeedback.body(preferred: preferred, note: note, counts: counts, version: version)
                copied = true
            }
        }
    }
}
