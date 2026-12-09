import SwiftUI

/// Atlas's background (Batch P): near-black like a darkroom, with the faintest Ink glow at the
/// top and a warm one low on the other side, so glass has something to catch. (Polish: the glow
/// was strong enough to read as navy; the approved preview is a neutral, warm black.)
/// Static: in Atlas the photos are what moves.
struct AtlasBackdrop: View {
    var body: some View {
        Canvas { canvas, size in
            canvas.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.atlasBase))
            let glows: [(CGPoint, Double, Color, Double)] = [
                (CGPoint(x: size.width * 0.15, y: size.height * 0.04), size.width * 0.95, .atlasGlow, 0.07),
                (CGPoint(x: size.width * 0.95, y: size.height * 0.78), size.width * 0.85, .atlasWarm, 0.08),
            ]
            for (centre, radius, color, alpha) in glows {
                canvas.fill(
                    Path(ellipseIn: CGRect(x: centre.x - radius, y: centre.y - radius, width: radius * 2, height: radius * 2)),
                    with: .radialGradient(Gradient(colors: [color.opacity(alpha), color.opacity(0)]),
                                          center: centre, startRadius: 0, endRadius: radius)
                )
            }
        }
    }
}

#Preview { AtlasBackdrop().ignoresSafeArea() }
