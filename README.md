# MindSpend

> **Stop impulse spending in 24 hours. Keep what actually makes you happy.**

MindSpend is a privacy-first, local-first Flutter app engineered to break impulse-spending loops without bank logins, spreadsheets, or shame.

## Key Features
- **Sub-90s Guest Onboarding (`v2.5`)**: Zero signup wall, Annual Impulse Leak + Life-Hours reveal, 3 Smart Daily Presets (`$30 / $50 / $75`), parking 1 *real* 24h temptation, deferred notification priming, press-and-hold Commitment Pledge, and **Founding Wave Pricing** (`Wave 1–5`).
- **Daily Safe-to-Spend Engine**: Dynamic daily guardrail with gentle **Auto-Smoothing** overspend recovery, exact weekly-conserving **Smart Weekend Buffer** (`0.85x` Mon–Thu / `1.20x` Fri–Sun), and guilt-free **Monthly Splurge Passes**.
- **24h / 48h / 72h Cooling-Off Vault**: Park temptations, get **Vault Buddy** votes (`🔥 Talk Me Out` / `✅ Worth It`), and tap **Skip & Save** to directly fund your **Dream Goal**.
- **Forgiving Habit Loop**: Check-In Streaks reward honesty over perfection, backed by a 72-hour zero-shame **Fresh-Slate** recovery and a **3-Day "$100 Rescue" Quest** for Free users.
- **Sunday Impulse Rescue Receipt & 4-Theme Studio**: Shareable receipt card with Spending Archetype + live switching across **Emerald Mint**, **Warm Oatmeal**, **Nordic Frost**, and **Neon Cyber**.

## Architecture
Layered MVVM + Repository pattern:
- `lib/domain/models/` — Immutable models (`BudgetSettings`, `TransactionItem`, `ImpulseItem`, `UserHabitState`, `FoundingWavePlan`)
- `lib/domain/services/` — Pure-Dart engines (`BudgetEngine`, `StreakEngine`, `ReceiptBuilder`)
- `lib/data/` — `LocalStorageService` (`shared_preferences`), `NotificationService`, `AnalyticsService`, `SubscriptionService`, and `FinanceRepository`
- `lib/ui/` — `AppThemeEngine` (4 themes) + feature views/ViewModels (`onboarding`, `home`, `dashboard`, `impulse_vault`, `insights`, `settings`)

## Strategy, Wave 1 Web Kit & Interactive Prototypes
- **Wave 1 Web Acquisition Kit:** [`landing/index.html`](landing/index.html) — Deploy-ready `mindspend.app` launch site with Live Wave 1 Counter (`1–100` Genesis Founders), zero-install *Life-Hours Impulse Calculator*, 60-Second Impulse Leak Quiz, Instant Web Vault Buddy Vote, and 7-Day No-Spend Bingo.
- **Native Phase 2 Configs:** Android Share Sheet (`ACTION_SEND`), `mindspend://` & App Links, `MindSpendWidgetProvider` (`android/app/src/main/`), and iOS `Info.plist` URL schemes + `Runner.entitlements` App Group & Associated Domains (`ios/Runner/`).
- **Strategy Docs:** [`docs/strategy/`](docs/strategy/) (`PRD_AND_STRATEGY.md`, `GROWTH_AND_RETENTION_PLAYBOOK.md`, `PRICING_WAVES_STRATEGY.md`, `IMPLEMENTATION_PLAN.md`)
- **Interactive HTML Prototypes:** [`docs/prototypes/`](docs/prototypes/) (`business_strategy_visual.html`, `onboarding_prototype_v25.html`, `prototype.html`, `theme_studio.html`)

## Development Commands
```bash
# Install dependencies
flutter pub get

# Static analysis (strict casts, inference, raw types)
dart analyze --fatal-infos

# Run full unit & widget test suite
flutter test -r expanded

# Production Web build
flutter build web --release
```
