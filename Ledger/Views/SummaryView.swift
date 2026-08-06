import SwiftData
import SwiftUI

/// This month's total spend, plus a plain per-category breakdown.
struct SummaryView: View {
    /// Scoped to the current month by a predicate so SwiftData does the filtering.
    @Query private var monthExpenses: [Expense]

    private let monthStart: Date

    init(referenceDate: Date = .now) {
        let calendar = Calendar.current
        // `dateInterval(of:for:)` only returns nil for a nonsensical calendar/date
        // pairing; falling back to a zero-length interval keeps the view honest
        // (it would show an empty month) rather than crashing.
        let interval = calendar.dateInterval(of: .month, for: referenceDate)
            ?? DateInterval(start: referenceDate, duration: 0)
        let start = interval.start
        let end = interval.end

        monthStart = start
        _monthExpenses = Query(
            filter: #Predicate<Expense> { $0.date >= start && $0.date < end },
            sort: \Expense.date,
            order: .reverse
        )
    }

    private var total: Decimal {
        monthExpenses.reduce(Decimal.zero) { $0 + $1.amount }
    }

    private var breakdown: [CategoryTotal] {
        Dictionary(grouping: monthExpenses, by: \.categoryValue)
            .map { category, expenses in
                CategoryTotal(
                    category: category,
                    total: expenses.reduce(Decimal.zero) { runningTotal, expense in
                        runningTotal + expense.amount
                    }
                )
            }
            .sorted { $0.total > $1.total }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(Money.formatted(total))
                            .font(.largeTitle.bold().monospacedDigit())
                        Text(monthStart.formatted(.dateTime.month(.wide).year()))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 6)
                }

                Section("By Category") {
                    if breakdown.isEmpty {
                        Text("Nothing logged this month.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(breakdown) { item in
                            HStack {
                                Label(item.category.rawValue, systemImage: item.category.symbolName)
                                Spacer(minLength: 8)
                                Text(Money.formatted(item.total))
                                    .font(.body.monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Summary")
        }
    }
}

private struct CategoryTotal: Identifiable {
    let category: ExpenseCategory
    let total: Decimal

    var id: String { category.rawValue }
}

#Preview {
    SummaryView()
        .modelContainer(LedgerStore.previewContainer())
}
