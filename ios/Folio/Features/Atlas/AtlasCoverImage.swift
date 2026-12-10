import SwiftUI

/// A month cover: its photo, or — for a month without photos yet — a quiet charcoal gradient
/// with a faint lilac light, in keeping with Atlas's neutral black (Batch P polish).
struct AtlasCoverImage: View {
    let photoID: UUID?

    var body: some View {
        Group {
            if let photoID {
                FullPhotoImage(photoID: photoID, rendition: .display, maxPixel: 1200)
            } else {
                LinearGradient(colors: [.atlasTileWritten, .atlasBase], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .overlay {
                        RadialGradient(colors: [.atlasRing.opacity(0.22), .clear], center: .topTrailing,
                                       startRadius: 0, endRadius: 320)
                    }
            }
        }
        .overlay {
            LinearGradient(stops: [.init(color: .black.opacity(0.35), location: 0),
                                   .init(color: .clear, location: 0.35),
                                   .init(color: .black.opacity(0.6), location: 1)],
                           startPoint: .top, endPoint: .bottom)
        }
        .accessibilityHidden(true)
    }
}
