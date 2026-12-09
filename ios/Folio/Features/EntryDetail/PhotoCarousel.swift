import SwiftUI

/// 4:3 paging photo carousel; a tap or pinch opens the photo full screen.
struct PhotoCarousel: View {
    let photoIDs: [UUID]
    let onOpen: (UUID) -> Void
    var cornerRadius: Double = Radius.photo
    /// Daylight and Atlas show the photos as a full-bleed hero of this height (Batch P polish).
    var heroHeight: Double?

    @State private var current: UUID?

    var body: some View {
        TabView(selection: $current) {
            ForEach(photoIDs, id: \.self) { id in
                Color.clear
                    .overlay { FullPhotoImage(photoID: id) }
                    .clipShape(.rect(cornerRadius: cornerRadius))
                    .tag(Optional(id))
                    .onTapGesture { onOpen(id) }
                    .gesture(MagnifyGesture().onEnded { value in
                        if value.magnification > 1.1 { onOpen(id) }
                    })
                    .accessibilityLabel("Photo")
                    .accessibilityAddTraits(.isButton)
                    .accessibilityHint("Opens the photo full screen")
                    .accessibilityAction { onOpen(id) }
            }
        }
        .tabViewStyle(.page(indexDisplayMode: photoIDs.count > 1 ? .automatic : .never))
        .modifier(CarouselSize(heroHeight: heroHeight))
        .clipShape(.rect(cornerRadius: cornerRadius))
        .onAppear { current = photoIDs.first }
    }
}

/// 4:3 in the page, or a fixed-height hero.
private struct CarouselSize: ViewModifier {
    let heroHeight: Double?

    func body(content: Content) -> some View {
        if let heroHeight {
            content.frame(height: heroHeight).frame(maxWidth: .infinity)
        } else {
            content.aspectRatio(4 / 3, contentMode: .fit)
        }
    }
}
