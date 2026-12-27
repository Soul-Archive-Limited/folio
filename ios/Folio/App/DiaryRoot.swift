import SwiftData
import SwiftUI

/// The app once the diary is open; Folio's launch screen while the iPhone still seals it.
struct DiaryRoot: View {
    let launcher: DiaryLauncher
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if let diary = launcher.diary {
                AppRootView()
                    .environment(diary.store)
                    .environment(diary.account)
                    .environment(diary.sync)
                    .modelContainer(diary.container)
            } else {
                ZStack { Color.bg; AppMark() }.ignoresSafeArea()
            }
        }
        // Before the scene is active, so the app sees its first `.active` as on any launch.
        .onAppear { launcher.open() }
        .onChange(of: scenePhase) { launcher.open() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.protectedDataDidBecomeAvailableNotification)) { _ in launcher.open() }
    }
}
