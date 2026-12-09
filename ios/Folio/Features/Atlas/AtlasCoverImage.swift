import SwiftUI

/// A month cover: its photo, or — for a month without photos yet — a dark Ink gradient.
struct AtlasCoverImage: View {
    let photoID: UUID?

    var body: some View {
        Group {
            if let photoID {
                FullPhotoImage(photoID: photoID, rendition: .display, maxPixel: 1200)
            } else {
                LinearGradient(colors: [.atlasGlow.opacity(0.85), .atlasBase], startPoint: .topLeading, endPoint: .bottomTrailing)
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
