# Implementation Notes — Assessment FL-004 (Expense Capture App)

## 1. Fictional Business Scenario & Synthetic Data
- **Client:** *NovaField Consulting* (fictional field engineering & consulting company).
- **Workflow:** Field staff log travel, meals, supplies, and lodging expenses and attach a local receipt image for verification before submission.
- **Synthetic Data:** Four initial mock expenses (`lib/data/mock_expenses.dart`) paired with three generated synthetic receipt PNGs (`assets/receipts/receipt_transit.png`, `receipt_meals.png`, `receipt_supplies.png`). No real company data or external APIs are used.

---

## 2. Architecture & Design Decisions

### State Management (`ChangeNotifier` + `ExpenseController`)
- `ExpenseController` (`lib/state/expense_controller.dart`) separates UI widgets from persistence logic.
- Screens listen via `ListenableBuilder`, keeping the dependency footprint minimal and easy to test.

### Persistence Approach (`shared_preferences` + Base64)
- **Why `shared_preferences`:** It works identically on **Android** and **Flutter Web** (enabling both emulator verification and a live web prototype link from a single codebase), whereas `sqflite` does not run natively on Web.
- **Why Base64 for local receipts:** Storing only a temporary file path from `image_picker` breaks after an app restart or browser reload. Encoding compressed images (`maxWidth: 1024`, `imageQuality: 65`) as Base64 inside the JSON record ensures attached receipts survive cold restarts on both Android and Web.
- **Seeding behavior:** A `novafield_expenses_seeded_v1` flag seeds demo data on first launch only. If the user deletes all expenses, the app preserves the empty state across restarts instead of re-seeding unexpectedly. A "Reset Demo Data" menu action restores the synthetic dataset on demand.

### Receipt Preview & Error Handling
- `ReceiptPreviewBox` (`lib/widgets/receipt_preview.dart`) renders `Image.memory` for user-picked receipts and `Image.asset` for bundled sample receipts.
- Malformed or missing image bytes fall back to a clear error placeholder rather than throwing.
- Tapping any receipt opens `InteractiveViewer` in a modal dialog for pinch/scroll zooming.

### Responsive & Overflow-Safe UI
- `ExpenseListScreen` uses `LayoutBuilder` with a `720px` breakpoint:
  - Narrow screens (`< 720px`) show a single-column list and push `ExpenseDetailScreen`.
  - Wider screens (`>= 720px`) render a master-detail split view.
- `ExpenseSummaryCard` uses `FittedBox` and `Wrap` so long currency totals and stat pills never overflow on `320px`-wide screens.

---

## 3. Acceptance Checks & Testing

All automated checks live in `test/widget_test.dart`:
1. **Serialization & Receipt Decoding:** Verifies `Expense.toJson()` / `fromJson()` and Base64 receipt byte round-trip.
2. **Restart Persistence:** Adds an expense via `ExpenseController`, creates a new `ExpenseController` instance, calls `load()`, and confirms the expense and receipt metadata survive.
3. **Validation & Core Workflow:** Submits an empty form (verifies title/amount errors), enters a negative amount (verifies `> 0` check), enters valid data, and verifies the new expense appears in the list.
4. **Empty State:** Clears all expenses and verifies the empty state UI and "Load Demo Data" action render.
5. **Small Screen Layout:** Runs the app at `320x568` physical size (`devicePixelRatio = 1.0`) and asserts zero layout/overflow exceptions.
