# Expense Tracker

A full-featured personal expense tracker built with Flutter. Local-only data storage (SQLite via `sqflite`), MVVM architecture, and `provider` for state management.

## Features

- Multiple accounts/wallets (cash, bank, card) with running balances
- Income, expense, and transfer transactions
- Custom categories with icons and colors, split by income/expense
- Recurring transactions (daily/weekly/monthly/yearly), auto-generated on app launch
- Monthly budgets per category with progress tracking
- Reports: expense-by-category pie chart, 6-month income vs. expense trend
- CSV export (shares via the OS share sheet)
- Light/dark theme, configurable currency symbol

## Architecture (MVVM)

```
lib/
  core/            # theme, constants, formatters, csv export (no business logic)
  data/            # AppDatabase (sqflite schema + seed data), db constants
  models/          # Plain Dart data classes (Account, Category, Transaction, Budget)
  repositories/    # SQL access layer — the only classes that talk to AppDatabase
  viewmodels/      # ChangeNotifier ViewModels — all business logic lives here
  views/           # Screens (Views) — read-only UI, delegate everything to a ViewModel
  widgets/         # Reusable presentational widgets shared across screens
```

Views never touch `sqflite` or repositories directly — they only read/call ViewModels via `provider` (`context.watch` / `context.read`). ViewModels never import Flutter widgets — they depend only on repositories and models, which keeps them unit-testable.

## Getting Started

This folder contains the `lib/` source and `pubspec.yaml` only (no platform folders), so you generate those locally with your installed Flutter SDK:

```bash
cd "Expanse Tracker"
flutter create --project-name expense_tracker .   # adds android/ios/etc. without touching lib/ or pubspec.yaml
flutter pub get
flutter run
```

Requires Flutter 3.19+ (Dart 3.3+). No network/API keys needed — everything is local.

## Notes

- Default accounts ("Cash", "Bank Account") and a starter set of categories are seeded automatically on first launch.
- Deleting an account or category that has linked transactions is blocked — remove/reassign those transactions first.
- Editing a transaction correctly reverses its old effect on account balances before applying the new one (important for transfers).
- Settings are in-memory only in this build; wire `SettingsViewModel` to `shared_preferences` if you want them to persist across app restarts.
