import SwiftData
import SwiftUI

@main
struct LedgerApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        // `containerForApp()` is cached in `LedgerStore`, so repeated body
        // evaluations reuse the same container rather than opening a new store.
        .modelContainer(LedgerStore.containerForApp())
    }
}
