import Foundation

/// Currency helpers shared by the UI and the App Intent.
enum Money {
    /// Ledger is single-currency for v1: everything is displayed in the device's
    /// currency, falling back to EUR when the locale doesn't specify one.
    static var currencyCode: String {
        Locale.current.currency?.identifier ?? "EUR"
    }

    static func formatted(_ amount: Decimal) -> String {
        amount.formatted(.currency(code: currencyCode))
    }

    /// Converts a value typed into Shortcuts/Siri into an exact `Decimal`.
    ///
    /// `Decimal(someDouble)` carries the binary floating-point error along with it
    /// (12.34 becomes 12.340000000000000512…), so the value is rounded to two
    /// fraction digits — the granularity of every currency Ledger displays.
    static func decimal(fromUserEntered value: Double) -> Decimal {
        guard value.isFinite else { return .zero }
        var raw = Decimal(value)
        var rounded = Decimal()
        NSDecimalRound(&rounded, &raw, 2, .plain)
        return rounded
    }
}
