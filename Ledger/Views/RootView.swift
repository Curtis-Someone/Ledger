import AppIntents
import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            ExpenseListView()
                .tabItem {
                    Label("Expenses", systemImage: "list.bullet")
                }

            SummaryView()
                .tabItem {
                    Label("Summary", systemImage: "chart.pie")
                }
        }
        .task {
            // Keeps the parameters of the donated App Shortcut (categories, payment
            // methods) in sync with the app's current enum cases.
            LedgerShortcuts.updateAppShortcutParameters()
        }
    }
}

#Preview {
    RootView()
        .modelContainer(LedgerStore.previewContainer())
}
