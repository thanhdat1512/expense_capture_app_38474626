# FieldExpense — Expense Capture Prototype (`expense_capture_app_38474626`)

**Assessment FL-004 | Individual Assignment — Flutter Development**

A standalone Flutter prototype for a fictional consulting firm (**NovaField Consulting**) that lets field staff capture expenses, attach local receipt images, preview receipts with zoom support, and persist state across app restarts using synthetic/mock data.

---

## Key Features

- **Enter & Edit Expenses:** Capture title, USD amount, category, date, and optional notes with form validation.
- **Local Receipt Attachment & Preview:**
  - Pick an image from the local device/computer (`image_picker`) or select a bundled synthetic sample receipt (`assets/receipts/`).
  - Live inline receipt thumbnail preview inside the form and full interactive zoom preview (`InteractiveViewer`) in both the form and detail view.
- **Persistent Local State:** Uses `shared_preferences` (JSON + Base64-encoded compressed receipt bytes) so created/edited expenses and their attached receipts survive app restarts on both Android and Web.
- **Responsive Layout (2 Screen Sizes):**
  - **Mobile (`< 720px`):** Single-column list with dedicated detail screen.
  - **Tablet / Web (`>= 720px`):** Master-detail split layout.
  - Tested against small `320x568` viewports for zero overflow.
- **Empty & Invalid State Handling:** Dedicated empty states (with "Load Demo Data" and "Clear Filter" actions) and strict input validation.

---

## Project Structure

```text
lib/
  data/
    mock_expenses.dart          # Synthetic NovaField Consulting dataset & sample receipts
  models/
    expense.dart                # Expense & ExpenseCategory models (JSON + Base64 helpers)
  screens/
    expense_list_screen.dart    # Main dashboard, category chips, responsive master-detail
    expense_form_screen.dart    # Add/Edit form, validation, local receipt picker & preview
    expense_detail_screen.dart  # Expense details + receipt preview & delete confirmation
  services/
    expense_storage_service.dart # SharedPreferences persistence & first-run seeding
  state/
    expense_controller.dart     # ChangeNotifier state & CRUD orchestration
  widgets/
    expense_summary_card.dart   # Overflow-safe summary header
    receipt_preview.dart        # Local receipt preview box + InteractiveViewer zoom dialog
  main.dart                     # App entry point & Material 3 theme
test/
  widget_test.dart              # Unit & widget tests (persistence, validation, small screen)
assets/
  receipts/                     # Synthetic PNG receipts for offline/demo testing
```

---

## Running Locally

```bash
flutter pub get
flutter test
flutter run
```

### Build Live Web Prototype

```bash
flutter build web --release
```

The output in `build/web/` can be deployed directly to GitHub Pages, Vercel, or Netlify for a live working prototype link.
