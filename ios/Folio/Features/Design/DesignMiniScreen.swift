import SwiftUI

/// What each design's home looks like, drawn small inside `DesignPhoneMini` (Batch P). It is
/// laid out at a fixed 108 × 228 pt and scaled by the phone; the diary's own newest photos fill
/// the tiles and covers, so the picker shows your pictures in each look.
struct DesignMiniScreen: View {
    let design: AppDesign
    let photoIDs: [UUID]

    static let size = CGSize(width: 108, height: 228)

    var body: some View {
        ZStack(alignment: .top) {
            switch design {
            case .classic: classic
            case .daylight: daylight
            case .atlas: atlas
            }
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .overlay(alignment: .bottom) { tabBar }
    }

    // MARK: Classic: warm paper, a soft aura, square photo days and the day's page under them

    private var classic: some View {
        ZStack(alignment: .topLeading) {
            Color(red: 0.96, green: 0.95, blue: 0.93)
            Circle().fill(Color(red: 0.72, green: 0.75, blue: 1).opacity(0.55)).frame(width: 110).blur(radius: 28).offset(x: 50, y: -20)
            Circle().fill(Color(red: 0.97, green: 0.84, blue: 0.7).opacity(0.55)).frame(width: 100).blur(radius: 28).offset(x: -30, y: 120)
            VStack(alignment: .leading, spacing: 6) {
                title("December", color: Self.ink)
                grid(round: false, dark: false)
                page(photo: 2)
                page(photo: 5)
            }
            .padding(.horizontal, 7)
            .padding(.top, 26)
        }
    }

    // MARK: Daylight: a lilac sky, round photo days, the day's sections in one card

    private var daylight: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient(colors: [Color(red: 0.72, green: 0.69, blue: 0.95), Color(red: 0.97, green: 0.96, blue: 0.99)],
                           startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 0.45))
            VStack(alignment: .leading, spacing: 6) {
                title("December", color: Color(red: 0.09, green: 0.09, blue: 0.16))
                grid(round: true, dark: false)
                VStack(alignment: .leading, spacing: 4) {
                    section("Journal", tint: Color(red: 0.2, green: 0.25, blue: 0.84))
                    section("To-do", tint: Color(red: 0.18, green: 0.6, blue: 0.33))
                    section("Calendar", tint: Color(red: 0.85, green: 0.52, blue: 0.12))
                    section("Tonight", tint: Color(red: 0.45, green: 0.35, blue: 0.8))
                }
                .padding(6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white.opacity(0.85), in: .rect(cornerRadius: 9))
            }
            .padding(.horizontal, 7)
            .padding(.top, 26)
        }
    }

    // MARK: Atlas: near-black, the month's cover photo, then a contact sheet of days

    private var atlas: some View {
        ZStack(alignment: .topLeading) {
            Color(red: 0.055, green: 0.06, blue: 0.047)
            VStack(alignment: .leading, spacing: 6) {
                ZStack(alignment: .bottomLeading) {
                    photo(0, fallback: Color(red: 0.3, green: 0.35, blue: 0.7))
                    LinearGradient(colors: [.clear, .black.opacity(0.55)], startPoint: .center, endPoint: .bottom)
                    VStack(alignment: .leading, spacing: 0) {
                        Text("December").font(.system(size: 15, weight: .bold)).tracking(-0.5)
                        Text("12 days kept").font(.system(size: 6, weight: .medium)).opacity(0.8)
                    }
                    .foregroundStyle(.white)
                    .padding(6)
                }
                .frame(height: 96)
                .clipShape(.rect(cornerRadius: 10))
                grid(round: false, dark: true)
            }
            .padding(.horizontal, 7)
            .padding(.top, 24)
        }
    }

    // MARK: Pieces

    private static let ink = Color(red: 0.09, green: 0.09, blue: 0.11)
    private static let accent = Color(red: 0.24, green: 0.3, blue: 0.86)
    /// Which days of the drawn month have a photo, and which is today.
    private static let photoDays = [1, 4, 8, 9, 12, 15, 17, 22, 24, 26, 29, 31]
    private static let today = 16
    private static let fallbacks: [Color] = [.init(red: 0.85, green: 0.6, blue: 0.4), .init(red: 0.4, green: 0.55, blue: 0.8),
                                             .init(red: 0.55, green: 0.7, blue: 0.5), .init(red: 0.75, green: 0.45, blue: 0.6)]

    private func title(_ text: LocalizedStringKey, color: Color) -> some View {
        Text(text).font(.system(size: 12, weight: .bold)).tracking(-0.3).foregroundStyle(color)
    }

    private func grid(round: Bool, dark: Bool) -> some View {
        let empty = dark ? Color.white.opacity(0.09) : Color.black.opacity(0.06)
        return Grid(horizontalSpacing: 2.5, verticalSpacing: 2.5) {
            ForEach(0..<5, id: \.self) { row in
                GridRow {
                    ForEach(0..<7, id: \.self) { column in
                        let day = row * 7 + column
                        let shape = round ? AnyShape(Circle()) : AnyShape(RoundedRectangle(cornerRadius: 3))
                        ZStack {
                            if let slot = Self.photoDays.firstIndex(of: day) {
                                photo(slot + (dark ? 1 : 0), fallback: Self.fallbacks[slot % Self.fallbacks.count])
                            } else {
                                empty
                            }
                        }
                        .frame(width: 11, height: 11)
                        .clipShape(shape)
                        .overlay { if day == Self.today { shape.stroke(Self.accent, lineWidth: 1.2) } }
                    }
                }
            }
        }
    }

    /// Classic's day panel: a page with its photo.
    private func page(photo slot: Int) -> some View {
        HStack(spacing: 5) {
            photo(slot, fallback: Self.fallbacks[slot % Self.fallbacks.count]).frame(width: 24, height: 24).clipShape(.rect(cornerRadius: 5))
            VStack(alignment: .leading, spacing: 3) {
                bar(width: 46, opacity: 0.5)
                bar(width: 58, opacity: 0.18)
                bar(width: 40, opacity: 0.18)
            }
        }
        .padding(5)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.7), in: .rect(cornerRadius: 9))
    }

    private func section(_ name: LocalizedStringKey, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(name).font(.system(size: 6, weight: .bold)).foregroundStyle(tint)
            bar(width: 70, opacity: 0.16)
        }
    }

    private func bar(width: Double, opacity: Double) -> some View {
        Capsule().fill(.black.opacity(opacity)).frame(width: width, height: 3)
    }

    @ViewBuilder private func photo(_ slot: Int, fallback: Color) -> some View {
        if photoIDs.isEmpty {
            fallback
        } else {
            PhotoTile(photoID: photoIDs[slot % photoIDs.count], cornerRadius: 0)
        }
    }

    /// The tab pill, and for Daylight and Atlas the "+" circle beside it.
    private var tabBar: some View {
        let dark = design == .atlas
        let fill = dark ? Color.white.opacity(0.12) : Color.white.opacity(0.85)
        return HStack(spacing: 4) {
            HStack(spacing: 9) {
                ForEach(0..<design.tabs.count, id: \.self) { index in
                    Circle()
                        .fill(index == 0 ? Self.accent : (dark ? Color.white.opacity(0.35) : Self.ink.opacity(0.3)))
                        .frame(width: 6, height: 6)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(fill, in: .capsule)
            if design.hasAddTab {
                Image(systemName: "plus")
                    .font(.system(size: 7, weight: .bold))
                    .foregroundStyle(dark ? Color.white : Self.ink)
                    .frame(width: 18, height: 18)
                    .background(fill, in: .circle)
            }
        }
        .padding(.bottom, 9)
    }
}
