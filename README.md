# FluxInvoice

A feature-rich, cross-platform invoice generator built with Flutter. Create professional invoices, manage clients and inventory, handle multi-currency conversions with live exchange rates, and generate PDF invoices — all with a polished Material 3 UI and full offline support.

---

## Table of Contents

- [Features](#features)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [File-by-File Walkthrough](#file-by-file-walkthrough)
- [Tech Stack & Dependencies](#tech-stack--dependencies)
- [Setup & Installation](#setup--installation)
- [Building](#building)
- [Usage Guide](#usage-guide)

---

## Features

- **Invoice Management** — Create, edit, delete, and preview invoices with a clean form-based UI
- **PDF Generation** — Generate professional A4 invoices with full Unicode currency symbol support (Noto Sans fonts)
- **Multi-Currency Support** — 35 major world currencies with live exchange rates from [Frankfurter API](https://frankfurter.dev)
- **Automatic Currency Conversion** — Inventory items in one currency are auto-converted when added to invoices in another currency
- **Exchange Rate Snapshots** — Each invoice stores the exchange rates at creation time, ensuring accurate historical revenue calculations
- **Client Management** — Save client details (name, email, phone, address, preferred currency) for quick reuse
- **Smart Client Autocomplete** — When creating an invoice, typing a client name suggests saved clients; selecting one auto-fills all fields and sets the preferred currency
- **New Client Prompt** — After creating an invoice for a new client, the app offers to save that client for future use
- **Inventory System** — Maintain a catalog of products/services with per-item currency support
- **Dashboard** — Total revenue card with real-time currency conversion to your global default currency, plus paid/pending invoice counts
- **Dark Mode** — Full light/dark theme support with Material 3 design
- **Onboarding Flow** — First-launch setup for business profile and default currency
- **Offline-First** — All data stored locally via Hive; exchange rates cached daily

---

## Architecture

FluxInvoice follows a **feature-based clean architecture** pattern with three layers per feature:

```
feature/
├── domain/       # Data models (Hive entities)
├── data/         # Repository + Riverpod providers
└── presentation/ # UI screens and widgets
```

**State Management**: [Riverpod](https://riverpod.dev) with code generation (`@riverpod` annotations)
**Local Database**: [Hive](https://docs.hivedb.dev) with typed boxes and auto-generated TypeAdapters
**PDF Engine**: [pdf](https://pub.dev/packages/pdf) + [printing](https://pub.dev/packages/printing) packages

### Data Flow

```
UI (ConsumerWidget)
  ↓ ref.watch(provider)
Provider (Riverpod)
  ↓ ref.watch(repositoryProvider)
Repository
  ↓ Hive Box CRUD
Hive (Local Storage)
```

### Currency Conversion Flow

```
Frankfurter API → CurrencyService → Hive cache (daily)
                                        ↓
                              latestRatesProvider (FutureProvider)
                                        ↓
                        convertCurrency(amount, from, to, rates)
```

Each invoice stores an `exchangeRates` snapshot at creation time. The dashboard uses these snapshots to convert all invoice totals to the user's global default currency for accurate revenue reporting.

---

## Project Structure

```
lib/
├── main.dart                                    # App entry point, Hive initialization
└── src/
    ├── app.dart                                 # MaterialApp with theme + routing
    ├── core/
    │   ├── constants/
    │   │   └── currencies.dart                  # 35 currencies: code, name, symbol
    │   ├── providers/
    │   │   └── currency_provider.dart           # Riverpod providers + convertCurrency()
    │   ├── services/
    │   │   ├── currency_service.dart            # Frankfurter API + Hive caching
    │   │   └── pdf_generator_service.dart       # PDF invoice generation
    │   └── theme/
    │       ├── app_theme.dart                   # Material 3 light/dark themes
    │       └── theme_provider.dart              # ThemeMode state notifier
    └── features/
        ├── clients/
        │   ├── data/
        │   │   ├── client_provider.dart         # Riverpod providers (generated)
        │   │   └── client_repository.dart       # Hive CRUD for clients
        │   ├── domain/
        │   │   └── client.dart                  # Client model (HiveType 4)
        │   └── presentation/
        │       └── clients_screen.dart          # Client list + add/edit form
        ├── home/
        │   └── presentation/
        │       ├── home_screen.dart             # Bottom nav shell + dashboard
        │       └── widgets/
        │           ├── dashboard_card.dart       # Revenue card with conversion
        │           └── recent_invoices_list.dart  # Pending invoices widget
        ├── inventory/
        │   ├── data/
        │   │   ├── inventory_provider.dart       # Riverpod providers (generated)
        │   │   └── inventory_repository.dart     # Hive CRUD for inventory
        │   ├── domain/
        │   │   └── inventory_item.dart           # InventoryItem model (HiveType 1)
        │   └── presentation/
        │       └── inventory_screen.dart         # Inventory list + add/edit form
        ├── invoice/
        │   ├── data/
        │   │   ├── invoice_provider.dart          # Riverpod providers (generated)
        │   │   └── invoice_repository.dart        # Hive CRUD for invoices
        │   ├── domain/
        │   │   └── invoice.dart                   # Invoice + InvoiceItem models (HiveType 2, 3)
        │   └── presentation/
        │       ├── create_invoice_screen.dart     # Invoice form + client autocomplete
        │       ├── invoices_screen.dart           # Invoice list with swipe-to-delete
        │       └── pdf_preview_screen.dart        # PDF preview + share/print
        ├── onboarding/
        │   └── presentation/
        │       └── onboarding_screen.dart         # First-launch profile setup
        └── settings/
            ├── data/
            │   ├── settings_provider.dart         # User profile provider (generated)
            │   └── settings_repository.dart       # Hive CRUD for settings
            ├── domain/
            │   └── user_profile.dart              # UserProfile model (HiveType 0)
            └── presentation/
                └── settings_screen.dart           # Profile editing + preferences
```

---

## File-by-File Walkthrough

### Entry Point

| File | Description |
|------|-------------|
| `main.dart` | Initializes Hive, registers all 5 TypeAdapters (`UserProfile`, `InventoryItem`, `InvoiceItem`, `Invoice`, `Client`), opens all typed Hive boxes, then launches the app inside a Riverpod `ProviderScope`. |
| `src/app.dart` | Root `MaterialApp` widget. Watches `themeModeProvider` for dark/light mode and `userProfileControllerProvider` to decide between `OnboardingScreen` (no profile) or `HomeScreen`. |

### Core — Theme

| File | Description |
|------|-------------|
| `core/theme/app_theme.dart` | Defines `AppTheme` with `lightTheme` and `darkTheme` using Material 3. Primary color: blue (`#2563EB`). Uses Google Fonts Outfit throughout. Configures `InputDecorationTheme`, `ElevatedButtonTheme`, `CardTheme`, `NavigationBarTheme`, and more. |
| `core/theme/theme_provider.dart` | `ThemeModeNotifier` (StateNotifier) with `toggle()` and `setMode()` methods. Exposed via `themeModeProvider`. |

### Core — Currency

| File | Description |
|------|-------------|
| `core/constants/currencies.dart` | Defines `AppCurrency` class and `kCurrencies` list (35 currencies with code/name/symbol). Includes `kCurrencySymbols` map for quick lookup and `currencySymbol()` helper function. |
| `core/services/currency_service.dart` | `CurrencyService` wraps an untyped Hive box. `getRates()` checks if today's rates are cached (date-key format `yyyy-MM-dd`), otherwise fetches from `https://api.frankfurter.dev/v1/latest?base=USD`, caches the result, and prunes entries older than 5 days. Falls back to last cached entry or `{'USD': 1.0}` on failure. |
| `core/providers/currency_provider.dart` | Exposes `currencyServiceProvider` (Provider) and `latestRatesProvider` (FutureProvider). Also defines `convertCurrency()` which converts amounts between currencies using the formula: `amount / fromRate * toRate` (all rates are relative to USD). |

### Core — PDF

| File | Description |
|------|-------------|
| `core/services/pdf_generator_service.dart` | Generates A4 PDF invoices. Loads Noto Sans Regular + Bold via `PdfGoogleFonts` for full Unicode currency symbol support. Builds header (invoice ID, date, sender info), receiver section, items table with currency-aware columns, total, and a footer. |

### Feature — Onboarding

| File | Description |
|------|-------------|
| `onboarding/presentation/onboarding_screen.dart` | Single-page form for first-time setup. Collects business name, email, phone, address, and default currency (dropdown). Validates required fields and saves a `UserProfile` to Hive. Includes gradient header and entrance animations. |

### Feature — Home & Dashboard

| File | Description |
|------|-------------|
| `home/presentation/home_screen.dart` | Shell widget with `NavigationBar` (5 tabs: Home, Invoices, Clients, Inventory, Settings). `DashboardScreen` shows a greeting based on time of day, the revenue card, and recent pending invoices. FAB visible on Home and Invoices tabs. |
| `home/presentation/widgets/dashboard_card.dart` | `DashboardCard` converts all invoice totals to the user's default currency using each invoice's stored exchange rate snapshot (falls back to latest rates). Displays total revenue with a gradient card, thin space between symbol and amount, and paid/pending counts. |
| `home/presentation/widgets/recent_invoices_list.dart` | Lists up to 5 pending invoices with client name, date, amount (in invoice's own currency), and a "mark as paid" button. Shows "All caught up!" when no pending invoices exist. |

### Feature — Invoices

| File | Description |
|------|-------------|
| `invoice/domain/invoice.dart` | `InvoiceItem` (HiveType 2): description, quantity, price, total. `Invoice` (HiveType 3): id, date, sender/receiver info, items, totalAmount, isPaid, currency, exchangeRates snapshot. |
| `invoice/data/invoice_repository.dart` | Standard Hive CRUD: `getAllInvoices()`, `addInvoice()`, `updateInvoice()`, `deleteInvoice()`. |
| `invoice/data/invoice_provider.dart` | `invoiceRepositoryProvider` + `InvoiceList` StateNotifier with add/delete/update/markAsPaid operations. |
| `invoice/presentation/create_invoice_screen.dart` | Full invoice creation form. Currency selector at top (locked during edit). Client name field with `Autocomplete<Client>` that searches saved clients — selecting one auto-fills email/phone/address and sets invoice currency to client's preferred currency. Add Item sheet searches inventory with currency conversion. On preview: saves invoice with exchange rate snapshot, then offers to save new clients. |
| `invoice/presentation/invoices_screen.dart` | List of all invoices with date avatar, client name, amount (in invoice currency), and paid/pending badge. Swipe-to-delete with confirmation dialog. Tap to edit. |
| `invoice/presentation/pdf_preview_screen.dart` | Wraps the `PdfPreview` widget from the `printing` package. Calls `PdfGeneratorService` to generate the PDF and provides print/share actions. |

### Feature — Clients

| File | Description |
|------|-------------|
| `clients/domain/client.dart` | `Client` (HiveType 4): id, name, email, phone, address, preferredCurrency. |
| `clients/data/client_repository.dart` | Standard Hive CRUD for clients. |
| `clients/data/client_provider.dart` | `clientRepositoryProvider` + `ClientList` StateNotifier with add/update/delete. |
| `clients/presentation/clients_screen.dart` | List view with initial-avatar, name, email, currency badge, phone. Swipe-to-delete with confirmation. Tap to edit in bottom sheet. FAB to add. Form includes name, email, phone, address, and preferred currency dropdown. |

### Feature — Inventory

| File | Description |
|------|-------------|
| `inventory/domain/inventory_item.dart` | `InventoryItem` (HiveType 1): id, name, price, unit, description, currency. |
| `inventory/data/inventory_repository.dart` | Standard Hive CRUD. |
| `inventory/data/inventory_provider.dart` | `inventoryRepositoryProvider` + `InventoryList` StateNotifier. |
| `inventory/presentation/inventory_screen.dart` | Similar to clients screen. Items show name, description, price with currency symbol, and "per unit" label. Bottom sheet form for add/edit with currency dropdown. |

### Feature — Settings

| File | Description |
|------|-------------|
| `settings/domain/user_profile.dart` | `UserProfile` (HiveType 0): businessName, email, phone, address, logoPath, defaultCurrency. |
| `settings/data/settings_repository.dart` | Stores/retrieves the single user profile from Hive. |
| `settings/data/settings_provider.dart` | `settingsRepositoryProvider` + `UserProfileController` with `saveProfile()`. |
| `settings/presentation/settings_screen.dart` | Profile header with initials avatar. Edit mode for business details. Currency picker (saves immediately). Dark mode toggle. About dialog with app version. |

---

## Tech Stack & Dependencies

### Core

| Package | Version | Purpose |
|---------|---------|---------|
| `flutter` | SDK | UI framework |
| `flutter_riverpod` | ^2.4.9 | State management |
| `riverpod_annotation` | ^2.3.3 | Riverpod code generation annotations |
| `hive_flutter` | ^1.1.0 | Local NoSQL database |
| `pdf` | ^3.10.4 | PDF document generation |
| `printing` | ^5.11.0 | PDF preview, print, share + PdfGoogleFonts |
| `http` | ^1.2.0 | HTTP client for exchange rate API |
| `uuid` | ^4.2.1 | Unique invoice ID generation |
| `intl` | ^0.19.0 | Date formatting |

### UI

| Package | Version | Purpose |
|---------|---------|---------|
| `google_fonts` | ^6.1.0 | Outfit font family |
| `flutter_iconly` | ^1.0.2 | Iconly icon set |
| `gap` | ^3.0.0 | Spacing widgets |
| `flutter_animate` | ^4.5.0 | Entrance animations |

### Dev / Code Generation

| Package | Version | Purpose |
|---------|---------|---------|
| `build_runner` | ^2.4.6 | Code generation runner |
| `riverpod_generator` | ^2.3.3 | Generates Riverpod provider code |
| `hive_generator` | ^2.0.1 | Generates Hive TypeAdapters |
| `freezed` | ^2.4.5 | Immutable class generation |
| `freezed_annotation` | ^2.4.1 | Freezed annotations |
| `json_serializable` | ^6.7.1 | JSON serialization |
| `json_annotation` | ^4.8.1 | JSON annotations |
| `flutter_launcher_icons` | ^0.14.1 | App icon generation |

---

## Setup & Installation

### Prerequisites

- Flutter SDK >= 3.1.0 (< 4.0.0)
- Dart SDK (bundled with Flutter)
- Android Studio / Xcode (for mobile builds)
- Visual Studio with C++ desktop workload (for Windows builds)

### Steps

```bash
# 1. Clone the repository
git clone https://github.com/<your-username>/flux-invoice.git
cd flux-invoice

# 2. Install dependencies
flutter pub get

# 3. Generate code (Hive adapters + Riverpod providers)
dart run build_runner build --delete-conflicting-outputs

# 4. Run the app
flutter run -d windows   # Desktop
flutter run -d chrome    # Web
flutter run              # Connected mobile device
```

---

## Building

### Android APK

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Windows

```bash
flutter build windows --release
# Output: build/windows/x64/runner/Release/
```

### iOS

```bash
flutter build ios --release
```

---

## Usage Guide

### First Launch — Onboarding

1. Enter your business name, email, phone, and address
2. Select your default currency (used for revenue calculations)
3. Tap **Get Started**

### Creating an Invoice

1. Tap the **+** FAB from Home or Invoices tab
2. Select the **invoice currency** at the top (defaults to your global currency)
3. Start typing a **client name** — saved clients appear as suggestions
   - Selecting a client auto-fills email, phone, address, and sets the invoice currency to their preferred currency
   - Or type a new client name manually
4. Tap **Add Item** to add line items:
   - Search your inventory or type a new item description
   - If an inventory item is in a different currency, the price auto-converts with a conversion note
   - New items are auto-saved to your inventory
5. Tap **Preview Invoice** to generate the PDF
   - If the client is new, you'll be prompted to save them for future use
6. From the PDF preview, you can **print** or **share** the invoice

### Managing Clients

- Navigate to the **Clients** tab
- Tap **+** to add a new client with their preferred currency
- Tap a client to edit, swipe left to delete

### Managing Inventory

- Navigate to the **Inventory** tab
- Add products/services with name, price, unit, description, and currency
- Items are suggested when adding to invoices

### Revenue Dashboard

The home screen displays your **total revenue** converted to your default currency. Each invoice's exchange rate snapshot ensures historical accuracy — changing your global currency recalculates everything correctly.

### Settings

- Edit your business profile
- Change your default currency (takes effect immediately on dashboard)
- Toggle dark mode

---

## Hive Type IDs

| ID | Model | Box Name |
|----|-------|----------|
| 0 | `UserProfile` | `settings` |
| 1 | `InventoryItem` | `inventory` |
| 2 | `InvoiceItem` | (nested in invoices) |
| 3 | `Invoice` | `invoices` |
| 4 | `Client` | `clients` |
| — | Exchange rates | `exchange_rates` (untyped) |

---

## API Reference

### Frankfurter Exchange Rate API

- **Endpoint**: `GET https://api.frankfurter.dev/v1/latest?base=USD`
- **Cached**: Once per day in Hive (date-keyed)
- **Fallback**: Last cached rates, then `{'USD': 1.0}`
- **Pruning**: Keeps last 5 days of cached rates

---

## License

This project is for personal/educational use.
