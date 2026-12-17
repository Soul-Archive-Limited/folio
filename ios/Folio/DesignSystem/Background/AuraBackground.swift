import SwiftUI

/// The slowly drifting colour aura behind glass (SPEC §3.5).
///
/// Three soft blobs drift on 18–30 s paths. Each blob is a radial gradient with a soft
/// edge rather than a live Gaussian blur: it looks the same as a 90 pt blur and costs a
/// fraction of the GPU time (DECISIONS.md, Phase 1). Static under Reduce Motion, paused
/// while the app isn't active.
struct AuraBackground: View {
    /// Month (1–12) for the seasonal hue shift; defaults to the current month.
    var month: Int = Calendar.current.component(.month, from: .now)
    /// Freezes the drift (screenshots, previews of static states).
    var isFrozen = false

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(SeasonEffectSetting.key) private var seasonSetting: SeasonEffectSetting = .auto
    @State private var lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
    /// Daylight and Atlas draw their own backgrounds here, so every screen and sheet that sits
    /// on the aura follows the chosen design (Batch P). Read directly, not from the
    /// environment: the lock and privacy-cover windows have no design environment.
    @AppStorage(AppDesign.key) private var design: AppDesign = .classic

    var body: some View {
        Group {
            switch design {
            case .classic: aura
            case .daylight: DaylightSky(isPaused: isPaused)
            case .atlas: AtlasBackdrop()
            }
        }
        .overlay { ThemeWash() }
        .overlay {
            if let season, design == .classic { SeasonalLayer(season: season) }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSProcessInfoPowerStateDidChange)) { _ in
            lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private var aura: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: isPaused)) { context in
            let time = isPaused ? 0 : context.date.timeIntervalSinceReferenceDate
            Canvas { canvas, size in
                for blob in AuraBlob.all {
                    blob.draw(in: &canvas, size: size, time: time)
                }
            }
        }
        .opacity(colorScheme == .dark ? 0.14 : 0.22)
        .hueRotation(.degrees(AuraBlob.seasonalHueShift(month: month)))
        .background(.bg)
    }

    /// The seasonal layer, unless it's off, Reduce Motion or Low Power Mode is on, or the
    /// background is frozen or paused (Batch I).
    private var season: Season? {
        guard !isPaused, !lowPower else { return nil }
        // Today's month, not the month on screen: paging the calendar doesn't change the season.
        return seasonSetting.season(month: Calendar.current.component(.month, from: AppClock.now))
    }

    private var isPaused: Bool {
        isFrozen || reduceMotion || scenePhase != .active
    }
}

#Preview("Light") {
    AuraBackground()
}

#Preview("Dark") {
    AuraBackground()
        .preferredColorScheme(.dark)
}
