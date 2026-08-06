import AppIntents
import Foundation

/// The fixed set of categories an expense can belong to.
///
/// Stored on `Expense` as its `rawValue` (a `String`) so the SwiftData schema stays
/// primitive, and used directly as an `AppEnum` so the App Intent can present a menu.
enum ExpenseCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case food = "Food"
    case transport = "Transport"
    case shopping = "Shopping"
    case bills = "Bills"
    case entertainment = "Entertainment"
    case other = "Other"

    var id: String { rawValue }

    /// Categories are stored as free-form strings; anything unrecognised falls back to `.other`.
    static func from(storedValue: String) -> ExpenseCategory {
        ExpenseCategory(rawValue: storedValue) ?? .other
    }
}

extension ExpenseCategory: AppEnum {
    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "Category")
    }

    static var caseDisplayRepresentations: [ExpenseCategory: DisplayRepresentation] {
        [
            .food: DisplayRepresentation(title: "Food", image: .init(systemName: "fork.knife")),
            .transport: DisplayRepresentation(title: "Transport", image: .init(systemName: "bus")),
            .shopping: DisplayRepresentation(title: "Shopping", image: .init(systemName: "bag")),
            .bills: DisplayRepresentation(title: "Bills", image: .init(systemName: "doc.text")),
            .entertainment: DisplayRepresentation(title: "Entertainment", image: .init(systemName: "film")),
            .other: DisplayRepresentation(title: "Other", image: .init(systemName: "ellipsis.circle"))
        ]
    }
}

extension ExpenseCategory {
    /// SF Symbol used in the list and summary rows.
    var symbolName: String {
        switch self {
        case .food: "fork.knife"
        case .transport: "bus"
        case .shopping: "bag"
        case .bills: "doc.text"
        case .entertainment: "film"
        case .other: "ellipsis.circle"
        }
    }
}
