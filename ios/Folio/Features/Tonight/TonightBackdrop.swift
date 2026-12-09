import SwiftUI

/// Tonight's backdrop (Batch P polish, from the approved previews): a photo of yours behind
/// the check-in — today's if there is one, else the latest. Daylight shows it soft and bright,
/// with the page coming through at the top for the title; Atlas blurs and darkens it, like a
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
                        .blur(radius: 18)
                        .saturation(1.25)
                        .brightness(-0.18)
                        .overlay {
                            LinearGradient(stops: [.init(color: .atlasBase.opacity(0.25), location: 0),
                                                   .init(color: .clear, location: 0.3),
                                                   .init(color: .atlasBase.opacity(0.85), location: 1)],
                                           startPoint: .top, endPoint: .bottom)
                        }
                } else {
                    FullPhotoImage(photoID: photoID, rendition: .display, maxPixel: 1400)
                        .overlay {
                            LinearGradient(stops: [.init(color: .daylightBase.opacity(colorScheme == .dark ? 0.92 : 0.75), location: 0),
                                                   .init(color: .daylightBase.opacity(0), location: 0.3),
                                                   .init(color: .daylightBase.opacity(0), location: 0.7),
                                                   .init(color: .daylightBase.opacity(colorScheme == .dark ? 0.8 : 0.5), location: 1)],
                                           startPoint: .top, endPoint: .bottom)
                        }
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}
