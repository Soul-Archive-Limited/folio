import SwiftUI

/// The top of Daylight's calendar (Batch P polish, from the approved preview): the month's own
/// cover photo, washed to grey and tinted lilac, fading into the page — so each month opens on
/// a memory of it. Months without a photo keep the drawn sky behind.
struct DaylightPhotoSky: View {
    let photoID: UUID?

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static let height: Double = 340

    var body: some View {
        ZStack {
            if let photoID {
                ZStack {
                    FullPhotoImage(photoID: photoID, rendition: .display, maxPixel: 1200)
                        .grayscale(1)
                        .brightness(colorScheme == .dark ? -0.1 : 0.22)
                    Color.themed(.daylightLilac).opacity(ThemeStore.shared.isTinted ? 0.5 : 1).blendMode(.multiply)
                }
                .compositingGroup()
                .opacity(colorScheme == .dark ? 0.5 : 0.6)
                .transition(.opacity)
                .id(photoID)
            }
        }
        .frame(height: Self.height)
        .frame(maxWidth: .infinity)
        .clipped()
        .mask {
            LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black, location: 0.35),
                                   .init(color: .clear, location: 1)],
                           startPoint: .top, endPoint: .bottom)
        }
        .animation(FolioMotion.standard(reduceMotion: reduceMotion), value: photoID)
        .frame(maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
