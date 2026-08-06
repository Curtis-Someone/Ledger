import AppIntents
import Foundation

/// The fixed set of ways an expense can be paid for.
///
/// Stored on `Expense` as its `rawValue` (a `String`).
enum PaymentMethod: String, Codable, CaseIterable, Identifiable, Sendable {
    case cash = "Cash"
    case card = "Card"
    case other = "Other"

    var id: String { rawValue }

    static func from(storedValue: String) -> PaymentMethod {
        PaymentMethod(rawValue: storedValue) ?? .other
    }
}

extension PaymentMethod: AppEnum {
    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "Payment Method")
    }

    static var caseDisplayRepresentations: [PaymentMethod: DisplayRepresentation] {
        [
            .cash: DisplayRepresentation(title: "Cash", image: .init(systemName: "banknote")),
            .card: DisplayRepresentation(title: "Card", image: .init(systemName: "creditcard")),
            .other: DisplayRepresentation(title: "Other", image: .init(systemName: "ellipsis.circle"))
        ]
    }
}

extension PaymentMethod {
    var symbolName: String {
        switch self {
        case .cash: "banknote"
        case .card: "creditcard"
        case .other: "ellipsis.circle"
        }
    }
}
