import Foundation
import OSLog
import SwiftData

/// Owns the one and only SwiftData container for the app.
///
/// Both the UI and `AddExpenseIntent` go through here. Because the intent is declared
/// in the app target, the system runs it inside the app's own process, so a single
/// process-wide container is enough — no app group or cross-process coordination needed.
///
/// The store is explicitly local: `cloudKitDatabase: .none` guarantees SwiftData never
/// attaches a CloudKit mirroring delegate, even if the entitlement is added by accident.
@MainActor
enum LedgerStore {
    static let schema = Schema([Expense.self])

    private static let logger = Logger(subsystem: "com.example.Ledger", category: "store")
    private static var cachedContainer: ModelContainer?

    /// The shared on-disk container, created lazily on first use.
    ///
    /// Throws rather than trapping so the App Intent can fail with a readable message
    /// instead of crashing a background launch.
    static func container() throws -> ModelContainer {
        if let cachedContainer { return cachedContainer }

        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .none
        )
        let container = try ModelContainer(for: schema, configurations: [configuration])
        cachedContainer = container
        logger.debug("Created on-disk model container")
        return container
    }

    /// Non-throwing accessor for the app's scene tree.
    ///
    /// If the on-disk store cannot be opened at launch there is no meaningful way to
    /// continue — an in-memory fallback would silently discard everything the user logs —
    /// so this traps loudly instead.
    static func containerForApp() -> ModelContainer {
        do {
            return try container()
        } catch {
            fatalError("Ledger could not open its local store: \(error)")
        }
    }

    /// Throwaway in-memory container used by SwiftUI previews.
    static func previewContainer(seeded: Bool = true) -> ModelContainer {
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: true,
            cloudKitDatabase: .none
        )
        // Previews are developer-only; trapping here surfaces schema mistakes immediately.
        let container = try! ModelContainer(for: schema, configurations: [configuration])

        if seeded {
            let context = container.mainContext
            let samples: [Expense] = [
                Expense(amount: 12.50, category: .food, paymentMethod: .card, note: "Lunch", date: .now),
                Expense(amount: 2.40, category: .transport, paymentMethod: .cash, date: .now.addingTimeInterval(-3_600)),
                Expense(amount: 59.99, category: .shopping, paymentMethod: .card, note: "Headphones", date: .now.addingTimeInterval(-86_400)),
                Expense(amount: 34.00, category: .bills, paymentMethod: .other, date: .now.addingTimeInterval(-172_800))
            ]
            for sample in samples { context.insert(sample) }
        }

        return container
    }
}
