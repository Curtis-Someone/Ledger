# Ledger

A private, local-first expense tracker for iOS 17+.

Everything lives in a SwiftData store on the device. There is no account, no
network code, no analytics, and no third-party dependency — the app links only
SwiftUI, SwiftData, and AppIntents.

The point of Ledger is that you rarely open it. Expenses are logged through the
**Add Expense** App Intent from Siri, the Action Button, or the Shortcuts app;
the app itself is a viewer.

## Requirements

- Xcode 16 or newer (the project uses file-system–synchronized groups,
  `objectVersion = 77`)
- iOS 17.0+

Open `Ledger.xcodeproj` and run the `Ledger` scheme.

## Layout

```
Ledger/
  LedgerApp.swift            App entry point; installs the shared model container
  Models/
    Expense.swift            The single @Model
    ExpenseCategory.swift    Fixed category enum (also the intent's AppEnum)
    PaymentMethod.swift      Fixed payment-method enum (also an AppEnum)
  Persistence/
    LedgerStore.swift        Owns the one ModelContainer, shared by UI + intent
  Intents/
    AddExpenseIntent.swift   The logging intent
    LedgerShortcuts.swift    AppShortcutsProvider — Siri phrases, Shortcuts tile
  Support/
    Money.swift              Currency formatting and Double -> Decimal conversion
  Views/
    RootView.swift           TabView shell
    ExpenseListView.swift    Reverse-chronological list, swipe to delete
    SummaryView.swift        This month's total + per-category breakdown
```

## The App Intent

`AddExpenseIntent` asks for amount, category, payment method, and an optional
note, writes an `Expense`, and replies `Saved €12.50 — Food`.

`openAppWhenRun` is `false`, so it runs in the background without interrupting
whatever is on screen. `LedgerShortcuts` donates it with phrases like
"Add an expense to Ledger", which is what makes it appear in Shortcuts, Siri,
and the Action Button's app-shortcut list.

To find it after installing: **Shortcuts → App Shortcuts → Ledger**, or assign
it in **Settings → Action Button → Shortcut**.

## Testing the intent

The App Shortcut is registered when the app first launches, so build and run the
app once before looking for it in Shortcuts. If you want to step through
`perform()` in the debugger while the intent runs from Shortcuts, use
**Debug → Attach to Process by PID or Name → Ledger** in Xcode.

## Assumptions made while building this

These were not specified in the brief; each is a small decision that would be
easy to revisit.

1. **Single currency, taken from the device locale.** `Money.currencyCode` uses
   `Locale.current.currency`, falling back to `EUR`. Amounts are stored as bare
   `Decimal` with no currency code attached, which is consistent with
   multi-currency being an explicit non-goal.
2. **Amounts are rounded to two decimal places.** Shortcuts hands over a
   `Double`, and `Decimal(someDouble)` inherits binary floating-point error
   (`12.34` → `12.340000000000000512…`). `Money.decimal(fromUserEntered:)`
   rounds to two fraction digits — the granularity of every currency the app
   displays — before storing.
3. **Zero and negative amounts are rejected.** The intent throws a readable
   error rather than recording them. There are no refunds or negative expenses
   in this model.
4. **The note is genuinely optional.** It is declared as `String?`, so Siri does
   not stop to ask for it and Shortcuts shows it as a blank field. It is *not*
   force-requested mid-conversation, which would make a required prompt out of
   an optional value. Whitespace-only notes are normalised to `nil`.
5. **The intent lives in the app target, not an extension.** The system runs it
   inside the app's own process, so a single process-wide `ModelContainer` is
   sufficient and no App Group is needed. If the intent is ever moved into a
   separate extension target, the store must move to a shared App Group
   container.
6. **`category` and `paymentMethod` are stored as `String`**, per the brief.
   Unrecognised values decode to `.other`, so a future rename cannot orphan
   existing rows.
7. **The intent saves explicitly** rather than relying on SwiftData's autosave.
   A background intent process can be torn down as soon as `perform()` returns,
   and an unsaved insert would be lost.
8. **`Expense.id` has no unique constraint.** It is always generated locally, so
   collisions aren't a real scenario, and SwiftData's `.unique` brings upsert
   semantics that aren't wanted here.
9. **The summary's month is fixed when the view is created.** Its `@Query`
   predicate captures the current month's bounds at `init`. Crossing midnight on
   the last day of a month with the app open and foregrounded would leave the
   view on the previous month until it is recreated.
10. **Failure to open the store traps at app launch** (`containerForApp()`), but
    the intent throws a readable error instead. Falling back to an in-memory
    store would silently discard what the user logs.
11. **Bundle identifier is `com.example.Ledger`** and signing is set to
    Automatic with no team. Set your own before running on a device.
12. **No app icon artwork.** The asset catalog has an empty `AppIcon` slot.
13. **No test target.** Nothing in the brief asked for one; the logic worth
    testing (`Money.decimal(fromUserEntered:)`, the category breakdown) is
    written as free functions and computed properties so it can be covered
    without restructuring.

## Not in this version

Budgets, recurring expenses, multi-currency, iCloud sync, editing an existing
expense, and authentication are all deliberately absent.
