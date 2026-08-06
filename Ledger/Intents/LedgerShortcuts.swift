import AppIntents

/// Publishes `AddExpenseIntent` to Shortcuts, Siri, and Spotlight the first time the
/// app is launched after install.
///
/// Every phrase has to contain `\(.applicationName)` or the system rejects it, and
/// "Ledger" is what users will actually say, so it reads naturally in all of them.
struct LedgerShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: AddExpenseIntent(),
            phrases: [
                "Add an expense to \(.applicationName)",
                "Log an expense in \(.applicationName)",
                "New expense in \(.applicationName)",
                "Track spending with \(.applicationName)"
            ],
            shortTitle: "Add Expense",
            systemImageName: "plus.circle.fill"
        )
    }

    static var shortcutTileColor: ShortcutTileColor { .navy }
}
