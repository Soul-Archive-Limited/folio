import SwiftUI

/// A small drawing of each design, so the choice is seen, not only read (Batch P). When the
/// diary already has a photo, the previews use it — your own picture, in each look.
struct DesignPreviewArt: View {
    let design: AppDesign
    let photoID: UUID?

    var body: some View {
        ZStack {
            switch design {
            case .classic: classic
            case .daylight: daylight
            case .atlas: atlas
            }
        }
        .frame(height: 150)
        .frame(maxWidth: .infinity)
        .clipShape(.rect(cornerRadius: 18))
        .accessibilityHidden(true)
    }

    // MARK: Classic — warm page, aura, rounded squares

    private var classic: some View {
        ZStack(alignment: .topLeading) {
            Color(red: 0.96, green: 0.95, blue: 0.93)
            Circle().fill(Color(red: 0.72, green: 0.75, blue: 1).opacity(0.5)).frame(width: 160).blur(radius: 40).offset(x: 140, y: -40)
            Circle().fill(Color(red: 0.95, green: 0.86, blue: 0.75).opacity(0.5)).frame(width: 140).blur(radius: 40).offset(x: -30, y: 70)
            VStack(alignment: .leading, spacing: 8) {
                Text("December").font(.system(size: 15, weight: .bold)).foregroundStyle(Color(red: 0.09, green: 0.09, blue: 0.11))
                grid(shape: .square, dark: false)
            }
            .padding(12)
        }
    }

    // MARK: Daylight — lilac sky, round days, the day's sections under it

    private var daylight: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient(colors: [Color(red: 0.74, green: 0.71, blue: 0.94), Color(red: 0.96, green: 0.95, blue: 0.98)],
                           startPoint: .top, endPoint: .center)
            Ellipse().fill(.white.opacity(0.7)).frame(width: 120, height: 40).blur(radius: 14).offset(x: 150, y: 6)
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("December").font(.system(size: 15, weight: .bold)).foregroundStyle(Color(red: 0.09, green: 0.09, blue: 0.16))
                    grid(shape: .circle, dark: false)
                }
                VStack(alignment: .leading, spacing: 6) {
                    sectionBar("Journal", tint: Color(red: 0.2, green: 0.25, blue: 0.84))
                    sectionBar("To-do", tint: Color(red: 0.18, green: 0.64, blue: 0.35))
                    sectionBar("Calendar", tint: Color(red: 0.85, green: 0.55, blue: 0.15))
                }
                .padding(8)
                .background(.white.opacity(0.75), in: .rect(cornerRadius: 12))
                .padding(.top, 24)
            }
            .padding(12)
        }
    }

    // MARK: Atlas — near-black, the month's photo, a contact sheet

    private var atlas: some View {
        ZStack(alignment: .topLeading) {
            Color(red: 0.055, green: 0.06, blue: 0.047)
            HStack(alignment: .top, spacing: 10) {
                ZStack(alignment: .bottomLeading) {
                    photo(fallback: [Color(red: 0.2, green: 0.25, blue: 0.84), Color(red: 0.55, green: 0.35, blue: 0.2)])
                    Text("December").font(.system(size: 20, weight: .bold)).tracking(-0.8)
                        .foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.5).padding(8)
                }
                .frame(width: 128, height: 126)
                .clipShape(.rect(cornerRadius: 14))
                grid(shape: .square, dark: true)
                    .padding(.top, 4)
            }
            .padding(12)
        }
    }

    // MARK: Pieces

    private enum TileShape { case square, circle }

    private func grid(shape: TileShape, dark: Bool) -> some View {
        let filled: Set<Int> = [2, 5, 9, 11, 16, 20, 23]
        let palette: [Color] = [.init(red: 0.85, green: 0.6, blue: 0.4), .init(red: 0.4, green: 0.55, blue: 0.8),
                                .init(red: 0.55, green: 0.7, blue: 0.5), .init(red: 0.75, green: 0.45, blue: 0.6)]
        return VStack(spacing: 4) {
            ForEach(0..<4, id: \.self) { row in
                HStack(spacing: 4) {
                    ForEach(0..<7, id: \.self) { col in
                        let index = row * 7 + col
                        let base = dark ? Color.white.opacity(0.08) : Color.black.opacity(0.07)
                        tile(shape: shape)
                            .fill(filled.contains(index) ? palette[index % palette.count] : base)
                            .overlay {
                                if index == 15 { tile(shape: shape).stroke(Color(red: 0.2, green: 0.25, blue: 0.84), lineWidth: 1.5) }
                            }
                            .frame(width: 13, height: 13)
                    }
                }
            }
        }
    }

    private func tile(shape: TileShape) -> AnyShape {
        shape == .circle ? AnyShape(Circle()) : AnyShape(RoundedRectangle(cornerRadius: 3.5))
    }

    private func sectionBar(_ title: LocalizedStringKey, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.system(size: 8, weight: .bold)).foregroundStyle(tint)
            RoundedRectangle(cornerRadius: 2).fill(.black.opacity(0.12)).frame(width: 64, height: 4)
            RoundedRectangle(cornerRadius: 2).fill(.black.opacity(0.08)).frame(width: 44, height: 4)
        }
    }

    @ViewBuilder private func photo(fallback: [Color]) -> some View {
        if let photoID {
            FullPhotoImage(photoID: photoID, rendition: .display, maxPixel: 400)
        } else {
            LinearGradient(colors: fallback, startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
}
