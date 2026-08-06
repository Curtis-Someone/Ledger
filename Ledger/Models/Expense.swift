import Foundation
import SwiftData

/// A single logged expense. This is the only persisted entity in Ledger.
///
/// `category` and `paymentMethod` are stored as `String` (the raw values of
/// `ExpenseCategory` / `PaymentMethod`) rather than as enums so that the
/// underlying store stays trivially readable and adding a case later cannot
/// invalidate rows that are already on disk.
@Model
final class Expense {
    var id: UUID
    var amount: Decimal
    var category: String
    var paymentMethod: String
    var note: String?
    var date: Date

    init(
        id: UUID = UUID(),
        amount: Decimal,
        category: ExpenseCategory,
        paymentMethod: PaymentMethod,
        note: String? = nil,
        date: Date = .now
    ) {
        self.id = id
        self.amount = amount
        self.category = category.rawValue
        self.paymentMethod = paymentMethod.rawValue
        self.note = Expense.normalized(note)
        self.date = date
    }

    /// Trims whitespace and treats an all-whitespace note as no note at all.
    static func normalized(_ note: String?) -> String? {
        guard let trimmed = note?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty else { return nil }
        return trimmed
    }
}

extension Expense {
    var categoryValue: ExpenseCategory {
        ExpenseCategory.from(storedValue: category)
    }

    var paymentMethodValue: PaymentMethod {
        PaymentMethod.from(storedValue: paymentMethod)
    }
}
