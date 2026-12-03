# MindSpend

> **Stop impulse spending in 24 hours. Keep what actually makes you happy.**

MindSpend is a privacy-first, local-first Flutter app engineered to break impulse-spending loops without bank logins, spreadsheets, or shame.

## Key Features
- **Sub-90s Guest Onboarding (`v2.5`)**: Zero signup wall, Annual Impulse Leak + Life-Hours reveal, 3 Smart Daily Presets (`$30 / $50 / $75`), parking 1 *real* 24h temptation, deferred notification priming, press-and-hold Commitment Pledge, and **Founding Wave Pricing** (`Wave 1–5`).
- **Daily Safe-to-Spend Engine**: Dynamic daily guardrail with gentle **Auto-Smoothing** overspend recovery, exact weekly-conserving **Smart Weekend Buffer** (`0.85x` Mon–Thu / `1.20x` Fri–Sun), and guilt-free **Monthly Splurge Passes**.
- **24h / 48h / 72h Cooling-Off Vault**: Park temptations, get **Vault Buddy** votes (`🔥 Talk Me Out` / `✅ Worth It`), and tap **Skip & Save** to directly fund your **Dream Goal**.
- **Forgiving Habit Loop**: Check-In Streaks reward honesty over perfection, backed by a 72-hour zero-shame **Fresh-Slate** recovery and a **3-Day "$100 Rescue" Quest** for Free users.
- **Sunday Impulse Rescue Receipt & 4-Theme Studio**: Shareable receipt card with Spending Archetype + live switching across **Emerald Mint**, **Warm Oatmeal**, **Nordic Frost**, and **Neon Cyber**.
- **Phase 3 Pro Moat (100% Local-First)**:
  - **On-Device Spending Pattern Coach**: Detects late-night impulse windows, weekend spending spikes (with 1-tap Smart Weekend Buffer activation), and recurring drains with zero cloud PII.
  - **Subscription Vampire Radar**: Tracks weekly/monthly/yearly recurring charges, calculates annual Dream Goal impact, and lets users **Slay** subscriptions to track annual savings.
  - **MindSpend Duo & Encrypted Backup (`MSBK1:`)**: Pair an accountability partner locally and export/restore passphrase-encrypted HMAC-authenticated backups.

## Architecture
Layered MVVM + Repository pattern:
- `lib/domain/models/` — Immutable models (`BudgetSettings`, `TransactionItem`, `ImpulseItem`, `UserHabitState`, `FoundingWavePlan`, `RecurringSubscription`, `DuoPartnerProfile`)
- `lib/domain/services/` — Pure-Dart engines (`BudgetEngine`, `StreakEngine`, `ReceiptBuilder`, `ShareIntentParser`, `VampireRadarEngine`, `SpendingPatternCoach`, `BackupExportService`)
- `lib/data/` — `LocalStorageService` (`shared_preferences`), `NotificationService` (`FlutterLocalNotificationService`), `HomeWidgetSyncService`, `BillingBridgeService`, `AnalyticsService`, `SubscriptionService`, and `FinanceRepository`
- `lib/ui/` — `AppThemeEngine` (4 WCAG-AA themes) + feature views/ViewModels (`onboarding`, `home`, `dashboard`, `impulse_vault`, `insights`, `settings`)

## Strategy, Wave 1 Web Kit & Mobile CI/Release
- **Wave 1 Web Acquisition Kit:** [`landing/index.html`](landing/index.html) — Deploy-ready `mindspend.app` launch site with Live Wave 1 Counter (`1–100` Genesis Founders), zero-install *Life-Hours Impulse Calculator*, 60-Second Impulse Leak Quiz, Instant Web Vault Buddy Vote, and 7-Day No-Spend Bingo.
- **Marketing Media, Guides & Sales Kit:** [`docs/marketing/`](docs/marketing/) — Interactive showcase & 1-click copy hub ([`media_and_sales_kit.html`](docs/marketing/media_and_sales_kit.html)), launch/sales/video scripts & store copy ([`LAUNCH_AND_SALES_PLAYBOOK.md`](docs/marketing/LAUNCH_AND_SALES_PLAYBOOK.md)), complete user guides ([`USER_GUIDES_AND_HOW_TO.md`](docs/marketing/USER_GUIDES_AND_HOW_TO.md)), and 4 promotional visuals under `docs/marketing/media/`.
- **Native Phase 2 Configs & CI Release:** Android Share Sheet (`ACTION_SEND`), `mindspend://` & App Links, `MindSpendWidgetProvider` (`android/app/src/main/`), Android core library desugaring (`android/app/build.gradle.kts`), iOS `Info.plist` URL schemes + `Runner.entitlements`, and automated GitHub Actions build workflow (`.github/workflows/ci_and_release.yml`) for Web, Android APK/AAB, and iOS release binaries.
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
