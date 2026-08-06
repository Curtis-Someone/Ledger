import SwiftData
import SwiftUI

/// Every expense, newest first. Read-only apart from swipe-to-delete —
/// logging happens through the App Intent.
struct ExpenseListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]

    var body: some View {
        NavigationStack {
            Group {
                if expenses.isEmpty {
                    ContentUnavailableView {
                        Label("No Expenses Yet", systemImage: "tray")
                    } description: {
                        Text("Log one with the \"Add Expense\" shortcut — from Siri, the Action Button, or the Shortcuts app.")
                    }
                } else {
                    List {
                        ForEach(expenses) { expense in
                            ExpenseRow(expense: expense)
                        }
                        .onDelete(perform: delete)
                    }
                }
            }
            .navigationTitle("Expenses")
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(expenses[index])
        }
        // Deletes are cheap and infrequent; saving immediately keeps the on-disk
        // store in step with what the list is showing.
        try? modelContext.save()
    }
}

private struct ExpenseRow: View {
    let expense: Expense

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: expense.categoryValue.symbolName)
                .foregroundStyle(.secondary)
                .frame(width: 22)

            VStack(alignment: .leading, spacing: 2) {
                Text(expense.categoryValue.rawValue)
                    .font(.body)

                if let note = expense.note {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Text("\(expense.paymentMethodValue.rawValue) · \(expense.date.formatted(date: .abbreviated, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            Text(Money.formatted(expense.amount))
                .font(.body.monospacedDigit())
                .fontWeight(.medium)
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    ExpenseListView()
        .modelContainer(LedgerStore.previewContainer())
}
