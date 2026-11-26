# Personal Finance & Spending Habit App — Implementation Plan

We will build a cross-platform **Flutter** mobile application in `/home/mustapha/Documents/Antigravity/finance_app` designed specifically to build **mindful spending habits** rather than just passively tracking past transactions.

## Core Habit-Building Features (MVP)

1. **Daily "Safe-to-Spend" Allowance & Monthly Budget**
   - Dynamically calculates how much you can comfortably spend *today* based on your remaining monthly budget and days left in the month—turning an abstract monthly limit into a clear daily target.
2. **Mindful Expense Logging ("Need vs. Want" + Mood Check)**
   - Fast expense entry where each purchase is tagged as a **Need** (essential) or **Want** (discretionary), along with category and an optional trigger/feeling tag (e.g., *Planned*, *Impulse*, *Social*, *Stress*) so you spot emotional spending triggers.
3. **24-Hour Impulse Cooling-Off Wishlist**
   - Tempted by an unplanned purchase? Log it into the **Cooling-Off Vault** with a 24h/48h timer. Once the timer expires, decide to either **Skip & Save** (celebrating money saved!) or **Buy Mindfully**.
4. **Habit Streaks & Spending Insights**
   - Track **Under-Budget / Mindful Days Streaks**, Need-vs-Want ratio breakdowns, category spending bars, and total money saved from skipped impulse buys.

---

## Architecture & Tech Stack

Following Flutter layered architecture best practices (`UI` -> `Domain` -> `Data`):

```mermaid
flowchart TD
    Views["UI Views (Screens & Widgets)"] --> VM["ViewModels (ChangeNotifier)"]
    VM --> Repo["FinanceRepository"]
    Repo --> Storage["LocalStorageService (SharedPreferences / JSON)"]
    VM --> Models["Domain Models (Expense, ImpulseItem, BudgetConfig)"]
```

- **Framework:** Flutter (Material 3, custom emerald/slate financial theme with dark & light mode support)
- **Persistence:** Local-first offline storage on device (`shared_preferences` JSON store, zero-setup, private by default, works across Android, iOS, Linux desktop, and Web)
- **Directory Structure:**
  - `lib/domain/models/` — Immutable models (`TransactionItem`, `ImpulseItem`, `BudgetSettings`, enums for `SpendIntent`, `SpendTrigger`, `ExpenseCategory`)
  - `lib/data/services/` — `LocalStorageService` for reading/writing JSON state locally
  - `lib/data/repositories/` — `FinanceRepository` managing transactions, impulse vault items, budget config, and sample starter data
  - `lib/ui/core/` — App theme, currency/date formatters, shared cards
  - `lib/ui/features/dashboard/` — Home screen with Daily Safe-to-Spend ring, Habit Streak badge, Need/Want split, and recent activity
  - `lib/ui/features/transactions/` — Mindful Add-Expense bottom sheet & full transaction history
  - `lib/ui/features/impulse_vault/` — Cooling-off timer list + "Saved vs Bought" tracker
  - `lib/ui/features/insights/` — Spending breakdown by category, Need vs. Want ratio, and emotional trigger analysis

---

## Execution Steps

1. **Initialize Flutter Project**: Scaffold the Flutter app in `/home/mustapha/Documents/Antigravity/finance_app` and add dependencies (`shared_preferences`, `intl`).
2. **Build Domain & Data Layers**: Implement models, JSON serialization, `LocalStorageService`, and `FinanceRepository`.
3. **Build UI Screens & Habit Workflows**: Implement bottom-navigation shell (`Home`, `Impulse Vault`, `Insights`, `Settings/Budget`) and the Mindful Expense entry sheet.
4. **Verify & Test**: Add unit & widget tests (`flutter test`) and run `dart analyze` to ensure zero issues.
