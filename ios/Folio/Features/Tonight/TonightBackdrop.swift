import SwiftUI

/// Tonight's backdrop (Batch P polish, from the approved previews): a photo of yours behind
/// the check-in — today's if there is one, else the latest. Daylight keeps only its colours,
/// blurred and pale, so the cards stay easy to read; Atlas blurs and darkens it, like a
/// darkroom print. Without photos it's the design's usual background.
struct TonightBackdrop: View {
    let photoID: UUID?

    @Environment(\.appDesign) private var design
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            AuraBackground()
            if let photoID {
                if design == .atlas {
                    FullPhotoImage(photoID: photoID, rendition: .display, maxPixel: 600)
                        .blur(radius: 18, opaque: true)
                        .saturation(1.25)
                        .brightness(-0.18)
                        .overlay {
                            LinearGradient(stops: [.init(color: .atlasBase.opacity(0.25), location: 0),
                                                   .init(color: .clear, location: 0.3),
                                                   .init(color: .atlasBase.opacity(0.85), location: 1)],
                                           startPoint: .top, endPoint: .bottom)
                        }
                } else {
                    FullPhotoImage(photoID: photoID, rendition: .display, maxPixel: 400)
                        .blur(radius: 44, opaque: true)
                        .saturation(1.2)
                        .overlay { Color.daylightBase.opacity(colorScheme == .dark ? 0.72 : 0.55) }
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}
