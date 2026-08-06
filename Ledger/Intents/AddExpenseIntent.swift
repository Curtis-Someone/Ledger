import AppIntents
import Foundation
import SwiftData

/// Logs an expense without opening the app.
///
/// This is Ledger's primary input path: Shortcuts, Siri, and the Action Button all
/// run this intent. `openAppWhenRun` stays `false` so logging never interrupts what
/// the user is doing.
struct AddExpenseIntent: AppIntent {
    static var title: LocalizedStringResource = "Add Expense"

    static var description = IntentDescription(
        "Logs an expense to Ledger. Everything stays on this device.",
        categoryName: "Expenses",
        searchKeywords: ["expense", "spend", "spending", "log", "money", "budget"]
    )

    /// Runs entirely in the background — no UI, no app switch.
    static var openAppWhenRun: Bool = false

    @Parameter(
        title: "Amount",
        description: "How much was spent.",
        requestValueDialog: "How much did you spend?"
    )
    var amount: Double

    @Parameter(
        title: "Category",
        description: "What the money went on.",
        requestValueDialog: "What category?"
    )
    var category: ExpenseCategory

    @Parameter(
        title: "Payment Method",
        description: "How it was paid for.",
        requestValueDialog: "How did you pay?"
    )
    var paymentMethod: PaymentMethod

    /// Optional: Siri won't stop to ask for it, and it's an empty field in Shortcuts.
    @Parameter(
        title: "Note",
        description: "An optional note.",
        requestValueDialog: "What's the note?"
    )
    var note: String?

    static var parameterSummary: some ParameterSummary {
        Summary("Log \(\.$amount) for \(\.$category) paid by \(\.$paymentMethod)") {
            \.$note
        }
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        let value = Money.decimal(fromUserEntered: amount)
        guard value > .zero else {
            throw AddExpenseError.invalidAmount
        }

        let container: ModelContainer
        do {
            container = try LedgerStore.container()
        } catch {
            throw AddExpenseError.storeUnavailable
        }

        let context = container.mainContext
        let expense = Expense(
            amount: value,
            category: category,
            paymentMethod: paymentMethod,
            note: note
        )
        context.insert(expense)

        do {
            // Save explicitly: the intent's process may be torn down as soon as it
            // returns, so waiting for an autosave pass is not safe here.
            try context.save()
        } catch {
            context.delete(expense)
            throw AddExpenseError.saveFailed
        }

        let confirmation = "Saved \(Money.formatted(value)) — \(category.rawValue)"
        return .result(value: confirmation, dialog: IntentDialog(stringLiteral: confirmation))
    }
}

enum AddExpenseError: Error, CustomLocalizedStringResourceConvertible {
    case invalidAmount
    case storeUnavailable
    case saveFailed

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .invalidAmount:
            "The amount has to be greater than zero."
        case .storeUnavailable:
            "Ledger couldn't open its local store, so nothing was saved."
        case .saveFailed:
            "Ledger couldn't save that expense. Nothing was recorded."
        }
    }
}
