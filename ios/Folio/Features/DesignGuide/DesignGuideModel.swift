import SwiftUI

/// Runs the design guide (Batch P polish): which design it's for, the current stop, and where
/// each stop's control is on screen. Whether a design's guide was seen is kept on this device.
@MainActor @Observable
final class DesignGuideModel {
    static let seenKey = "designGuideSeen"

    private(set) var design: AppDesign?
    private(set) var index = 0
    /// Control frames in global coordinates, reported by `.designGuideAnchor(_:)`.
    var anchors: [DesignGuideStep: CGRect] = [:]

    var steps: [DesignGuideStep] { design.map(DesignGuideStep.steps(for:)) ?? [] }
    var current: DesignGuideStep? { steps.indices.contains(index) ? steps[index] : nil }
    var isRunning: Bool { current != nil }
    var isLast: Bool { index == steps.count - 1 }

    func start(_ design: AppDesign) {
        guard !DesignGuideStep.steps(for: design).isEmpty else { return }
        Self.markSeen(design)
        index = 0
        self.design = design
    }

    func next() { if isLast { finish() } else { index += 1 } }
    func back() { if index > 0 { index -= 1 } }
    func finish() { design = nil; index = 0 }

    /// DEBUG: UI tests and screenshots (`-FolioNoTour YES`) keep it away unless `-FolioDesignGuide YES`.
    static var allowed: Bool {
        #if DEBUG
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: "FolioDesignGuide") { return true }
        return !defaults.bool(forKey: "FolioNoTour") && !defaults.bool(forKey: "com.apple.TipKit.HideAllTips")
        #else
        return true
        #endif
    }

    static func hasSeen(_ design: AppDesign, defaults: UserDefaults = .standard) -> Bool {
        (defaults.stringArray(forKey: seenKey) ?? []).contains(design.rawValue)
    }

    static func markSeen(_ design: AppDesign, defaults: UserDefaults = .standard) {
        var seen = Set(defaults.stringArray(forKey: seenKey) ?? [])
        seen.insert(design.rawValue)
        defaults.set(seen.sorted(), forKey: seenKey)
    }
}

extension EnvironmentValues {
    @Entry var designGuide: DesignGuideModel?
    /// True while something covers the app (the launch greeting), so the guide waits.
    @Entry var designGuideHold = false
}

extension View {
    /// Reports this view's frame as the control for a design-guide stop.
    func designGuideAnchor(_ step: DesignGuideStep) -> some View {
        modifier(DesignGuideAnchor(step: step))
    }
}

private struct DesignGuideAnchor: ViewModifier {
    let step: DesignGuideStep
    @Environment(\.designGuide) private var guide

    func body(content: Content) -> some View {
        content.onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
            guide?.anchors[step] = frame
        }
    }
}
