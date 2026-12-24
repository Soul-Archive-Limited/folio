import SwiftUI

/// iPad and other wide windows (Batch L): lists and timelines keep a readable column, centred,
/// instead of stretching rows and cover photos across a 13-inch screen. Below the limit (iPhone,
/// narrow Split View) it changes nothing.
struct ReadableWidth: ViewModifier {
    var maxWidth: Double = 760
    /// A `List` takes the larger of its safe area and its margin on each side, where a `ScrollView`
    /// adds them up. Beside the iPad sidebar (a leading safe area) the list's margin has to include it.
    var isList = false
    @State private var width: Double = 0
    @State private var safeArea = EdgeInsets()

    func body(content: Content) -> some View {
        let extra = max(0, (width - maxWidth) / 2)
        content
            .contentMargins(.leading, isList && extra > 0 ? extra + safeArea.leading : extra, for: .scrollContent)
            .contentMargins(.trailing, isList && extra > 0 ? extra + safeArea.trailing : extra, for: .scrollContent)
            .onGeometryChange(for: Double.self) { $0.size.width } action: { width = $0 }
            .onGeometryChange(for: EdgeInsets.self) { EdgeInsets(top: 0, leading: $0.safeAreaInsets.leading, bottom: 0, trailing: $0.safeAreaInsets.trailing) } action: { safeArea = $0 }
    }
}

extension View {
    func readableWidth(_ maxWidth: Double = 760, isList: Bool = false) -> some View {
        modifier(ReadableWidth(maxWidth: maxWidth, isList: isList))
    }
}
