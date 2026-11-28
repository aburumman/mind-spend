# MindSpend v2.0 — Technical Implementation Plan (Flutter)

We will build **MindSpend v2.0** as a cross-platform **Flutter** mobile application in `/home/mustapha/Documents/Antigravity/finance_app`, engineered from Day 1 for **high retention, sub-5-second capture friction, local-first privacy, and App Store subscription readiness**.

---

## 1. Core Architectural Pillars (v2 Upgrades)

1. **Zero-Friction Capture First**
   - 1-tap preset chips (`+$5 Coffee`, `+$15 Meal`, `+$25 Treat`) + custom keypad.
   - Forgiving **8:30 PM Wind-Down Check-In** (`🎉 No-Spend Day!` 1-tap action).
   - Ready hooks for **Home Screen Widgets** (`home_widget`) and **OS Share-to-Vault** (`receive_sharing_intent`) in Phase 2.
2. **Forgiving Habit & Auto-Smoothing Engine**
   - Pure Dart domain service (`BudgetEngine`) calculating dynamic Daily Safe-to-Spend, Auto-Smoothing overspend recovery, Smart Weekend Buffer weighting, Check-In Streaks, and Monthly Splurge Passes.
3. **24h/48h Cooling-Off Vault + Dream Goal Funding**
   - Local scheduled notifications (`flutter_local_notifications`) when a Vault timer expires and for the user-configured Evening Wind-Down Check-In.
   - Every **"Skip & Save"** directly increments the user's personalized **Dream Goal Progress Bar** (e.g., *Kyoto Trip — $345 / $1,500*) and appends to the **Sunday Impulse Rescue Receipt**.
4. **4 Switchable Design Systems**
   - `AppThemeEngine` supporting **Emerald Mint**, **Warm Oatmeal**, **Nordic Frost**, and **Neon Cyber** with instant live switching persisted locally.
5. **Monetization & Telemetry Readiness**
   - Clean `SubscriptionService` interface (mocked locally for MVP testing; drop-in swap for `purchases_flutter` / RevenueCat in production).
   - Zero-PII `AnalyticsService` interface logging funnel events (`onboarding_step`, `vault_item_resolved`, `paywall_viewed`, `receipt_shared`).

---

## 2. Layered Flutter Architecture (MVVM + Repository)

```mermaid
flowchart TD
    Views["UI Views & Interactive Sheets\n(Onboarding, Dashboard, Vault, Insights, Receipt, Paywall)"] --> VM["ViewModels (ChangeNotifier)"]
    VM --> Domain["Domain Services\n(BudgetEngine, StreakEngine, ReceiptBuilder)"]
    VM --> Repo["FinanceRepository"]
    Repo --> Storage["LocalStorageService (SharedPreferences / JSON)"]
    VM --> Notif["NotificationService (Vault Expiry & 8:30 PM Check-In)"]
    VM --> Sub["SubscriptionService (RevenueCat-Ready Interface)"]
```

### Directory Layout
```text
lib/
├── data/
│   ├── repositories/
│   │   └── finance_repository.dart
│   └── services/
│       ├── analytics_service.dart
│       ├── local_storage_service.dart
│       ├── notification_service.dart
│       └── subscription_service.dart
├── domain/
│   ├── models/
│   │   ├── budget_settings.dart       # Daily budget, weekend buffer, splurge passes, dream goal
│   │   ├── impulse_item.dart          # Vault item, expiry, buddy vote status, resolution
│   │   ├── transaction_item.dart      # Amount, Need/Want, EmotionalTrigger, timestamp
│   │   └── user_habit_state.dart      # Check-in streak, no-spend days, total rescued
│   └── services/
│       ├── budget_engine.dart         # Safe-to-Spend + Auto-Smoothing + Weekend Buffer math
│       └── streak_engine.dart         # Forgiving streak & Splurge Pass rules
└── ui/
    ├── core/
    │   ├── theme/                     # Emerald Mint, Warm Oatmeal, Nordic Frost, Neon Cyber
    │   └── widgets/                   # SafeToSpendCard, QuickChips, RescueReceiptModal
    └── features/
        ├── onboarding/                # 9-step quiz, Annual Leak calculator, Pledge, Trial Paywall
        ├── dashboard/                 # Daily Safe-to-Spend, Wind-Down Banner, Quick-Log
        ├── impulse_vault/             # Timers, Vault Buddy share prompt, Skip & Save celebration
        ├── insights/                  # Trigger analytics, Need/Want pulse, Sunday Rescue Receipt
        └── settings/                  # Theme switcher, Dream Goal editor, Budget & Paywall preview
```

---

## 3. Execution Milestones

- **Milestone 1 — Project Scaffold & Core Engines:** Run `flutter create`, implement `domain/models`, `BudgetEngine`, `StreakEngine`, and unit tests (`flutter test`) validating auto-smoothing, weekend buffers, and forgiving streaks.
- **Milestone 2 — Local Persistence & Theme Studio:** Implement `LocalStorageService`, `FinanceRepository`, and all 4 switchable themes.
- **Milestone 3 — 9-Step Onboarding & Transparent Paywall:** Build the interactive quiz, Annual Impulse Leak reveal, Dream Goal picker, Press-and-Hold Commitment Pledge, and 7-Day Trial Paywall + Downsell.
- **Milestone 4 — Core Habit Loop & Viral Receipt:** Build Dashboard, 1-Tap Quick-Log, 24h Cooling-Off Vault, Vault Buddy vote prompt, and the Shareable Sunday Impulse Rescue Receipt.
- **Milestone 5 — QA & Static Verification:** Run `dart analyze`, full unit + widget tests, and live device/emulator verification.
