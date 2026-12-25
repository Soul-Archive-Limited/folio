import SwiftUI

/// Folio's mood mark: a small face in the mood's colour, from a frown to an open grin (owner
/// request, December 2026; it was a ring that filled up). Drawn, not an emoji, so it looks the
/// same at every size, in every design and on the web (`Mood.tsx` draws the same shapes on the
/// same 100-unit square). `nil` is a plain outlined face: no mood set.
struct MoodGlyph: View {
    let mood: Mood?
    var size: Double = 22

    var body: some View {
        Canvas { context, canvas in
            context.scaleBy(x: canvas.width / 100, y: canvas.height / 100)
            if let mood {
                draw(mood, in: &context)
            } else {
                drawOutline(in: &context)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    /// Below this the brows and cheeks would only blur, and the lines need more weight.
    private var isSmall: Bool { size < 24 }

    private func draw(_ mood: Mood, in context: inout GraphicsContext) {
        let disc = Path(ellipseIn: CGRect(x: 0, y: 0, width: 100, height: 100))
        context.fill(disc, with: .color(mood.color))
        if !isSmall {
            context.fill(disc, with: .linearGradient(Gradient(colors: [.white.opacity(0.32), .white.opacity(0)]),
                                                     startPoint: CGPoint(x: 50, y: 0), endPoint: CGPoint(x: 50, y: 75)))
        }
        // A deep shade of the face's own colour reads softer than black, in light and dark.
        let ink = GraphicsContext.Shading.color(Color(red: 0.16, green: 0.12, blue: 0.2).opacity(0.86))
        let line = StrokeStyle(lineWidth: isSmall ? 9 : 6.5, lineCap: .round, lineJoin: .round)

        if mood == .bright {
            for x in [32.0, 68.0] {
                context.stroke(curve(from: CGPoint(x: x - 9, y: 45), through: CGPoint(x: x, y: 31), to: CGPoint(x: x + 9, y: 45)), with: ink, style: line)
            }
        } else {
            let radius = isSmall ? 6.5 : 5.5
            let y = mood == .heavy ? 46.0 : 42.0
            for x in [34.0, 66.0] {
                context.fill(Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)), with: ink)
            }
        }
        if mood == .heavy, !isSmall {
            context.stroke(segment(from: CGPoint(x: 24, y: 35), to: CGPoint(x: 39, y: 28)), with: ink, style: StrokeStyle(lineWidth: 5, lineCap: .round))
            context.stroke(segment(from: CGPoint(x: 76, y: 35), to: CGPoint(x: 61, y: 28)), with: ink, style: StrokeStyle(lineWidth: 5, lineCap: .round))
        }
        if mood.rawValue >= Mood.good.rawValue, !isSmall {
            for x in [20.0, 80.0] {
                context.fill(Path(ellipseIn: CGRect(x: x - 7, y: 53, width: 14, height: 10)), with: .color(Color(red: 0.93, green: 0.27, blue: 0.35).opacity(0.35)))
            }
        }
        switch mood {
        case .heavy: context.stroke(curve(from: CGPoint(x: 33, y: 75), through: CGPoint(x: 50, y: 54), to: CGPoint(x: 67, y: 75)), with: ink, style: line)
        case .low: context.stroke(curve(from: CGPoint(x: 36, y: 70), through: CGPoint(x: 50, y: 60), to: CGPoint(x: 64, y: 70)), with: ink, style: line)
        case .steady: context.stroke(segment(from: CGPoint(x: 36, y: 66), to: CGPoint(x: 64, y: 66)), with: ink, style: line)
        case .good: context.stroke(curve(from: CGPoint(x: 32, y: 61), through: CGPoint(x: 50, y: 81), to: CGPoint(x: 68, y: 61)), with: ink, style: line)
        case .bright:
            var grin = Path()
            grin.move(to: CGPoint(x: 29, y: 57))
            grin.addLine(to: CGPoint(x: 71, y: 57))
            grin.addCurve(to: CGPoint(x: 29, y: 57), control1: CGPoint(x: 69, y: 89), control2: CGPoint(x: 31, y: 89))
            grin.closeSubpath()
            context.fill(grin, with: ink)
            context.stroke(grin, with: ink, style: StrokeStyle(lineWidth: 4, lineJoin: .round))
        }
    }

    private func drawOutline(in context: inout GraphicsContext) {
        let ink = GraphicsContext.Shading.foreground
        let line = StrokeStyle(lineWidth: 7.5, lineCap: .round)
        context.stroke(Path(ellipseIn: CGRect(x: 4, y: 4, width: 92, height: 92)), with: ink, style: line)
        for x in [35.0, 65.0] {
            context.fill(Path(ellipseIn: CGRect(x: x - 5.5, y: 36.5, width: 11, height: 11)), with: ink)
        }
        context.stroke(curve(from: CGPoint(x: 32, y: 61), through: CGPoint(x: 50, y: 79), to: CGPoint(x: 68, y: 61)), with: ink, style: line)
    }

    private func curve(from start: CGPoint, through control: CGPoint, to end: CGPoint) -> Path {
        Path { path in
            path.move(to: start)
            path.addQuadCurve(to: end, control: control)
        }
    }

    private func segment(from start: CGPoint, to end: CGPoint) -> Path {
        Path { path in
            path.move(to: start)
            path.addLine(to: end)
        }
    }
}

/// The composer's mood button and its picker (Batch J).
struct ComposerMoodButton: View {
    @Binding var mood: Mood?
    @State private var showsPicker = false

    var body: some View {
        Button { showsPicker = true } label: {
            MoodGlyph(mood: mood, size: mood == nil ? 21 : 25)
                .foregroundStyle(.ink)
                .frame(width: Spacing.minHitTarget, height: Spacing.minHitTarget)
                .contentShape(.rect)
        }
        .help("Mood")
        .accessibilityLabel(mood.map { String(localized: "Mood, \($0.title)") } ?? String(localized: "Mood"))
        .accessibilityIdentifier("composer.mood")
        .popover(isPresented: $showsPicker) {
            VStack(spacing: Spacing.m) {
                Text("How did the day feel?").folioFont(.headline).foregroundStyle(.ink)
                MoodFaceRow(mood: $mood, faceSize: 42) { showsPicker = false }
                if mood != nil {
                    Button("Clear") { mood = nil; showsPicker = false }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.accentText)
                        .frame(minHeight: Spacing.minHitTarget)
                }
            }
            .padding(.horizontal, Spacing.m)
            .padding(.top, Spacing.l)
            .padding(.bottom, mood == nil ? Spacing.l : Spacing.xs)
            .presentationCompactAdaptation(.popover)
        }
    }
}

/// The five faces with their words, for the composer's popover and Tonight. Choosing one lifts
/// it and quiets the others; choosing it again clears it.
struct MoodFaceRow: View {
    @Binding var mood: Mood?
    let faceSize: Double
    var onPick: () -> Void = {}

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // Five words side by side don't fit at accessibility sizes: one per line there.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.xs))
            : AnyLayout(HStackLayout(spacing: 0))
        layout {
            ForEach(Mood.allCases) { face($0) }
        }
        .folioHaptic(.selection, trigger: mood)
    }

    private func face(_ option: Mood) -> some View {
        let isOn = mood == option
        let inRow = !dynamicTypeSize.isAccessibilitySize
        let layout = inRow ? AnyLayout(VStackLayout(spacing: Spacing.xs)) : AnyLayout(HStackLayout(spacing: Spacing.s))
        return Button {
            withAnimation(reduceMotion ? FolioMotion.reduced : .spring(duration: 0.35, bounce: 0.35)) { mood = isOn ? nil : option }
            onPick()
        } label: {
            layout {
                MoodGlyph(mood: option, size: faceSize)
                    .shadow(color: option.color.opacity(isOn ? 0.55 : 0), radius: 10, y: 4)
                    .scaleEffect(isOn && !reduceMotion ? 1.14 : 1)
                    .padding(4)
                    .overlay { if isOn && reduceMotion { Circle().strokeBorder(.ink, lineWidth: 2) } }
                Text(option.title)
                    .font(.footnote.weight(isOn ? .bold : .medium))
                    .foregroundStyle(isOn ? AnyShapeStyle(.ink) : AnyShapeStyle(.inkSecondary))
                    .lineLimit(1)
            }
            .opacity(mood == nil || isOn ? 1 : 0.55)
            .frame(minWidth: Spacing.minHitTarget, maxWidth: inRow ? .infinity : nil, minHeight: Spacing.minHitTarget)
            .contentShape(.rect)
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(option.title)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
