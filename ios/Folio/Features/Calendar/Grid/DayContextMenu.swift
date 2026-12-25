import SwiftUI

/// Long-press menu on a day (SPEC §6.2): new entry or task for that day.
struct DayContextMenu: View {
    let day: DayKey
    @Environment(DiaryStore.self) private var store
    @Environment(\.newItemRequest) private var request

    var body: some View {
        Button("New entry", image: .folioPageNew) { request?.send(.entry(day)) }
        if store.showsTodo {
            Button("New task", image: .folioTodo) { request?.send(.task(day)) }
        }
    }
}
