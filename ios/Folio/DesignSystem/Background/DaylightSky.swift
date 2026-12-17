import SwiftUI

/// Daylight's background (Batch P): a lilac morning sky at the top with soft clouds, fading
/// into a cool, almost-white page (a deep violet night in dark mode). Drawn, not a photo, so
/// it's sharp on every screen and costs nothing to ship. The clouds drift very slowly and stop
/// under Reduce Motion, while the app isn't active and when frozen.
struct DaylightSky: View {
    var isPaused = false

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        // A theme colour other than Ink tints the sky (December 2026).
        let sky = ThemeStore.shared.isTinted ? Color.accent.opacity(colorScheme == .dark ? 0.32 : 0.38) : Color.daylightSky
        TimelineView(.animation(minimumInterval: 1.0 / 20, paused: isPaused)) { context in
            let time = isPaused ? 0 : context.date.timeIntervalSinceReferenceDate
            Canvas { canvas, size in
                let skyHeight = size.height * 0.46
                canvas.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.daylightBase))
                canvas.fill(
                    Path(CGRect(x: 0, y: 0, width: size.width, height: skyHeight)),
                    with: .linearGradient(
                        Gradient(stops: [
                            .init(color: sky, location: 0),
                            .init(color: sky.opacity(0.75), location: 0.55),
                            .init(color: .daylightBase, location: 1),
                        ]),
                        startPoint: .zero, endPoint: CGPoint(x: 0, y: skyHeight)
                    )
                )
                for cloud in Self.clouds {
                    cloud.draw(in: &canvas, size: size, skyHeight: skyHeight, time: time,
                               strength: colorScheme == .dark ? 0.22 : 0.7)
                }
            }
        }
    }

    private static let clouds: [Cloud] = [
        Cloud(x: 0.12, y: 0.10, radius: 0.34, drift: 0.035, period: 46),
        Cloud(x: 0.62, y: 0.05, radius: 0.30, drift: 0.04, period: 58),
        Cloud(x: 0.92, y: 0.20, radius: 0.36, drift: 0.03, period: 52),
        Cloud(x: 0.36, y: 0.27, radius: 0.28, drift: 0.045, period: 64),
        Cloud(x: 0.78, y: 0.36, radius: 0.24, drift: 0.03, period: 40),
    ]

    /// A soft puff: a few overlapping radial gradients, so the edge reads as cloud, not circle.
    private struct Cloud {
        let x: Double, y: Double, radius: Double, drift: Double, period: Double

        func draw(in canvas: inout GraphicsContext, size: CGSize, skyHeight: Double, time: Double, strength: Double) {
            let dx = sin(time / period * 2 * .pi) * drift * size.width
            let centre = CGPoint(x: x * size.width + dx, y: y * skyHeight * 2)
            let r = radius * size.width
            for (offset, scale) in [(-0.45, 0.7), (0.0, 1.0), (0.5, 0.75)] {
                let c = CGPoint(x: centre.x + offset * r, y: centre.y + (scale < 1 ? r * 0.12 : 0))
                let rr = r * scale
                canvas.fill(
                    Path(ellipseIn: CGRect(x: c.x - rr, y: c.y - rr * 0.6, width: rr * 2, height: rr * 1.2)),
                    with: .radialGradient(
                        Gradient(colors: [.daylightCloud.opacity(strength), .daylightCloud.opacity(0)]),
                        center: c, startRadius: 0, endRadius: rr
                    )
                )
            }
        }
    }
}

#Preview("Light") { DaylightSky().ignoresSafeArea() }
#Preview("Dark") { DaylightSky().ignoresSafeArea().preferredColorScheme(.dark) }
