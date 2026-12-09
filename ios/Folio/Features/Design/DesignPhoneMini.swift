import SwiftUI

/// A small iPhone showing one design's home (Batch P): a black bezel, the Dynamic Island and
/// the drawn screen, scaled to whatever width the picker gives it.
struct DesignPhoneMini: View {
    let design: AppDesign
    let photoIDs: [UUID]
    let isSelected: Bool

    /// Bezel and screen at the drawn size; the whole phone scales as one.
    private static let bezel: Double = 4
    private static let size = CGSize(width: DesignMiniScreen.size.width + bezel * 2,
                                     height: DesignMiniScreen.size.height + bezel * 2)

    var body: some View {
        GeometryReader { proxy in
            let scale = proxy.size.width / Self.size.width
            phone
                .scaleEffect(scale, anchor: .topLeading)
        }
        .aspectRatio(Self.size.width / Self.size.height, contentMode: .fit)
        .padding(5)
        .overlay {
            RoundedRectangle(cornerRadius: 26)
                .strokeBorder(.accent, lineWidth: isSelected ? 2.5 : 0)
        }
        .shadow(color: .black.opacity(isSelected ? 0.22 : 0.1), radius: isSelected ? 14 : 6, y: isSelected ? 8 : 3)
        .accessibilityHidden(true)
    }

    private var phone: some View {
        DesignMiniScreen(design: design, photoIDs: photoIDs)
            .clipShape(.rect(cornerRadius: 17))
            .overlay(alignment: .top) {
                Capsule().fill(.black).frame(width: 30, height: 9).padding(.top, 5)
            }
            .padding(Self.bezel)
            .background(Color(red: 0.08, green: 0.08, blue: 0.09), in: .rect(cornerRadius: 21))
            .frame(width: Self.size.width, height: Self.size.height)
    }
}
