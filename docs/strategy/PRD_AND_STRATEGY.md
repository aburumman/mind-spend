# Product Requirements Document (PRD) & Commercial Strategy — v2.0

**Product Name:** MindSpend  
**Tagline:** *"Stop impulse spending in 24 hours. Keep what actually makes you happy."*  
**Document Version:** 2.0 (Executive Product Strategy Overhaul)  
**Branch:** `strategy/v2-executive-pm-overhaul`  
**Target Market:** Global Tier-1 English (US, UK, CA, AU) → EU & Global Localization  
**Platforms:** iOS & Android (Flutter) + Web-to-App Quiz Acquisition Funnel  

---

## 1. Strategic Positioning & Unfair Advantage

### The Category Re-Frame
MindSpend is **NOT** a "budgeting app." Consumers hate the word *budget*—it triggers the same psychological resistance as the word *diet*.
- **Old Category (Red Ocean):** Personal Finance / Expense Tracker (competing with YNAB, Monarch, Copilot, Rocket Money — high churn, bank-sync headaches, $8–$15 CPI).
- **New Category (Blue Ocean):** **Impulse Control & Mindful Spending Coach** (sits at the intersection of **Calm/Noom** behavioral wellness and **Duolingo** micro-habit loops).

### Core Value Proposition ("The 10-Second Promise")
1. **Before you buy:** Park temptations in the **24-Hour Cooling-Off Vault** (1 tap via iOS/Android Share Sheet from Amazon, TikTok Shop, or Safari). 70%+ of impulses evaporate overnight.
2. **Every morning:** Check **one calm number** on your Home Screen Widget—your **Daily Safe-to-Spend**—with zero spreadsheets and zero bank passwords required.
3. **Every evening (8:30 PM):** Spend **15 seconds** on a warm Wind-Down Check-In to tap *No-Spend Day* or tag 1–2 purchases (*Need vs. Want*), keeping your forgiving habit streak alive.
4. **Every Sunday:** Get your Spotify-Wrapped-style **Impulse Rescue Receipt** showing exact dollars saved and what real-life dream goal that money just funded.

---

## 2. Target Audience & High-LTV Customer Segments

| Segment | Profile | Core Emotional Trigger | Willingness to Pay (WTP) | Acquisition Channel |
| :--- | :--- | :--- | :---: | :--- |
| **1. "Scroll-to-Cart Maya" (Primary)** | 23–34, earns $55k–$110k, heavy Amazon / TikTok Shop / DoorDash user | Late-night boredom & stress spending; paycheck evaporates despite good salary | **High ($59.99/yr)** — saves $150–$400/mo | TikTok UGC ("De-influencing"), IG Reels, Web Quiz |
| **2. "Neurodivergent / ADHD Alex" (High-Retention Niche)** | 20–40, struggles with dopamine-driven impulse control & executive dysfunction | Traditional 30-category apps feel impossible; needs visual guardrails & timers | **Very High ($59.99/yr)** — massive word-of-mouth | Reddit (`r/ADHD`, `r/ADHDwomen`), ADHD TikTok creators |
| **3. "Intentional Couple / Jordan & Sam" (Expansion)** | 27–42, shared goals (house, travel, wedding) | Wants guilt-free fun money + playful accountability without nagging | **Very High ($79.99/yr Duo)** | Vault Buddy viral invites + Podcast sponsorships |

---

## 3. Core Behavioral Architecture (Fixing the Day-4 Logging Cliff)

Every top-grossing habit app solves two problems: **Activation Friction** (first 3 minutes) and **Habit Decay** (Days 4–14).

```mermaid
flowchart TD
    T["Trigger: Online Temptation or Purchase"] --> C1{"How captured?"}
    C1 -- "Browsing Amazon / TikTok" --> S1["1-Tap OS Share Sheet\n'Share to MindSpend Vault'"]
    C1 -- "Quick Cash / Card Spend" --> S2["Home Screen Widget\n(1-Tap +$5 / +$15 / +$25)"]
    C1 -- "Apple Pay / Wallet Tap" --> S3["On-Device Automation\nLock-Screen Need/Want Tap"]
    C1 -- "Forgot all day" --> S4["8:30 PM Wind-Down Push\n'No-Spend Day?' or 15s Log"]

    S1 --> V["24h/48h Cooling-Off Vault\n+ Optional Vault Buddy Vote"]
    V --> D{"Timer Expires"}
    D -- "Skip & Save" --> R1["🎉 Dollars Rescued!\nFunds Dream Goal + Receipt"]
    D -- "Buy Mindfully" --> R2["Logged as Guilt-Free Want\nAuto-Smoothed Allowance"]

    S2 --> R3["Safe-to-Spend Updates Live"]
    S3 --> R3
    S4 --> R4["Check-In Streak Protected\n(Forgiving Habit Loop)"]
```

### The 5 Non-Negotiable Behavioral Mechanics
1. **Zero-Friction Capture:** Never force a user to open the app 5 times/day. Support Home Screen Widgets, 1-tap preset chips, OS Share Sheet ("Share to Vault"), and optional local Apple Pay Shortcut automation.
2. **Forgiving Streaks (Anti-Shame Design):**
   - **Check-In Streak** increments whenever the user completes their 15-second evening check-in—*even if they overspent*. Honesty is rewarded; perfection is not required.
   - **2 Monthly "Splurge Passes":** Guilt-free planned splurge days (birthdays, dates, travel) that protect under-budget badges.
   - **Auto-Smoothing Recovery:** Overspend by $20 today? We gently trim $2/day across the next 10 days instead of flashing a scary `-$20 RED` deficit tomorrow.
3. **Dream Goal Anchoring (Opportunity Cost Reframing):** Don't just say *"Saved $85."* Translate every skipped impulse into their personal dream goal: *"That $85 just funded 14% of your Kyoto Flight 🇯🇵!"*
4. **Social Vault Buddy (Built-In K-Factor):** Users can invite 1 trusted friend or partner. When parking an item in the Vault, optionally tap **"Ask Buddy"** → Buddy gets a 1-tap vote: `🔥 Talk Me Out of It` vs `✅ Actually Worth It`.
5. **Sunday Impulse Rescue Receipt:** Weekly shareable thermal-receipt visual summarizing items resisted, dollars saved, biggest weakness hour (e.g., *11:15 PM*), and current Dream Goal progress.

---

## 4. Phased Feature Roadmap (MVP → Scale → Moat)

### Phase 1: Core Habit & Revenue Engine (MVP — Weeks 1–6)
| ID | Feature | Impact | Tier |
| :--- | :--- | :--- | :--- |
| **F-01** | **9-Step Quiz Onboarding + Annual Impulse Leak Calculator + Commitment Pledge** | Drives 75% completion & 15%+ S1 trial start | Free |
| **F-02** | **Dynamic Daily Safe-to-Spend Engine + Auto-Smoothing Recovery** | Core daily retention hook | Free |
| **F-03** | **1-Tap Quick-Log Chips + Need/Want + Emotional Trigger Tagging** | Sub-5-second logging (<3 taps) | Free |
| **F-04** | **24h/48h/72h Cooling-Off Vault + Dream Goal Progress Bar** | Primary "Aha!" & ROI proof | Free (3 active) / **Pro (Unlimited + Custom Timers)** |
| **F-05** | **Forgiving Check-In Streaks + 2 Splurge Passes + 8:30 PM Wind-Down Push** | Doubles D14/D30 retention | Free (1 pass) / **Pro (Unlimited Freezes)** |
| **F-06** | **Sunday "Impulse Rescue Receipt" (Shareable Story Card)** | Organic viral loop | Free (watermarked) / **Pro (Custom Themes)** |
| **F-07** | **4 Curated Themes (Emerald Mint, Warm Oatmeal, Nordic Frost, Neon Cyber)** | Delight & personalization | Free (2 themes) / **Pro (All 4 + Custom Icons)** |
| **F-08** | **Transparent 7-Day Trial Paywall + Downsell Flow (RevenueCat)** | Immediate cashflow & unit economics | Core Revenue |

### Phase 2: Frictionless Capture & Viral Loops (Weeks 7–12)
| ID | Feature | Impact | Tier |
| :--- | :--- | :--- | :--- |
| **F-09** | **iOS & Android Home Screen / Lock Screen Widgets** | +25% D30 retention via ambient awareness | **Pro** |
| **F-10** | **OS Share Sheet ("Share to MindSpend Vault")** | Intercepts Amazon/TikTok Shop at exact impulse moment | **Pro** |
| **F-11** | **Vault Buddy Accountability Voting (Deep-Link Invite Loop)** | Drives 0.25+ viral K-factor | Free (1 buddy) / **Pro (Group/Partner Mode)** |
| **F-12** | **Smart Weekend Buffer** (Lower Mon–Thu allowance → 2x Sat–Sun budget) | Solves real-world weekend spending spikes | **Pro** |
| **F-13** | **Apple Pay Shortcut / Android Wallet Notification Quick-Capture** | Eliminates manual entry while staying 100% private/local | **Pro** |

### Phase 3: Intelligence & Expansion Moat (Months 4–6)
| ID | Feature | Impact | Tier |
| :--- | :--- | :--- | :--- |
| **F-14** | **On-Device AI Spending Pattern Coach** (*"You spend 64% of impulse wants Thu/Fri after 9 PM — activate Night Shield?"*) | Deep personalization & churn reduction | **Pro** |
| **F-15** | **Subscription Vampire Radar** (Tracks recurring charges + shows annualized cost) | Instant $100–$400/yr savings win | **Pro** |
| **F-16** | **Encrypted Cloud Sync & MindSpend Duo (Couples Plan)** | Multi-device retention & $79.99/yr ARPU expansion | **Pro / Duo** |

---

## 5. Monetization & Unit Economics Engine

### Pricing Architecture (Designed for Positive Paid UA ROAS)
We reject underpricing. At `$4.99/mo`, paid acquisition cannot scale. Our pricing mirrors top-grossing wellness & fintech leaders (Calm, Noom, Copilot, Opal):

| Plan | Price | Effective Monthly | Positioning | Target Mix |
| :--- | :---: | :---: | :--- | :---: |
| **Monthly** | **$9.99 / mo** | $9.99 | Price anchor (makes Annual look like a steal) | 15% |
| **Annual (Default Selected)** | **$59.99 / yr** | **$4.99 / mo** (50% off) | **7-Day Free Trial** + Transparent Trial Timeline | **65%** |
| **Exit / Win-Back Downsell** | **$39.99 / yr** | $3.33 / mo | Triggered *only* once when dismissing primary paywall ("One-Time Welcome Offer") | 12% |
| **Founding Lifetime** | **$149.99 once** | — | High upfront cashflow for subscription-averse buyers | 8% |

### Paywall Placement Strategy (Multi-Surface, Non-Spammy)
1. **Surface 1 — End of Onboarding (80% of all revenue):** Immediately after the user sees their personalized *Annual Impulse Leak* (e.g., `$2,340/yr`), selects their *Dream Goal*, and signs the *Commitment Pledge*. Uses the **Transparent Trial Timeline** (Day 1: Unlock everything → Day 5: Reminder notification → Day 7: Subscription begins, cancel anytime).
2. **Surface 2 — Contextual ROI Paywall (High Intent):** When a Free user attempts to add a 4th active Vault item, enable Smart Weekend Buffer, or clicks the Vault after rescuing `$100+` (*"MindSpend already saved you $145. Unlock unlimited protection for $4.99/mo."*).
3. **Surface 3 — Win-Back Lifecycle Push (Day 14 & Payday):** Sent on the 1st or 15th of the month with a 48-hour 33% discount offer.

### Target Financial Model (Year 1 Scale Scenario)
- **Target Blended CPI:** `$3.20` (blend of Organic TikTok/ASO at `$0` + Paid TikTok/Meta/Web-to-App at `$4.50`).
- **Trial Start Rate:** `16%` of installs → **Trial-to-Paid Conversion:** `45%` → **7.2% Paid Conversion Rate**.
- **Blended Gross First-Year ARPPU:** `$58.00` → **Net after Store/Stripe fees (~20% blended via Web-to-App):** `$46.40`.
- **Day-365 Net LTV per Install:** `7.2% × $46.40 = $3.34` (plus Year-2 renewals at 55% retention → **2-Year LTV = $5.18**).
- **LTV : CAC Ratio:** `1.6x` (scaling to `2.5x+` as Web-to-App and organic K-factor compound).

---

## 6. User Acquisition & Growth Playbook

### Channel 1: The "Web-to-App" Impulse Audit Funnel (Highest Margin Paid Channel)
- Run short-form video ads on TikTok & Meta to `mindspend.app/audit` (*"Calculate your hidden Annual Impulse Leak in 60 seconds"*).
- User completes the 9-step quiz on the web, sees their personalized leak number, subscribes via **Stripe / Apple Pay Web** (**2.9% fee vs. Apple's 30% tax!**), and receives an instant deep link to download the Flutter app already unlocked.

### Channel 2: UGC "De-Influencing" Creator Army (Organic + Spark Ads)
- Partner with 25–50 micro-creators (`10K–100K` followers) in `#loudbudgeting`, `#deinfluencing`, `#underconsumptioncore`, and `#ADHDhacks`.
- **Winning Creative Hooks (Tested First 3 Seconds):**
  1. *"POV: You put every TikTok Shop temptation in a 24-hour vault for 30 days. Here's my receipt..."*
  2. *"I deleted my budgeting app because it made me feel broke. This one only gives me ONE number a day."*
  3. *"My best friend gets to vote NO whenever I try to buy stuff after 11 PM."*
- Boost top 10% organic winners as Paid Spark Ads.

### Channel 3: Built-In Product Virality (K-Factor = 0.25–0.35)
- **Sunday Impulse Rescue Receipt:** Designed specifically for vertical 9:16 IG Stories & TikTok—hides sensitive income/bank balances while bragging about *"Resisted 4 impulses • Saved $218 toward Japan Trip"*.
- **Vault Buddy Invite:** Natural, non-spammy reason to text a partner or friend a deep link (*"Help me decide if I actually need these $110 headphones"*).

### Channel 4: App Store Optimization (ASO) & Apple Search Ads
- **Primary Title:** `MindSpend: Stop Impulse Buying` (high-intent exact-match keywords beat generic brand names).
- **Subtitle:** `Daily Budget & 24h Spend Vault`
- **Keyword Clusters:** `stop impulse buying`, `no spend challenge`, `safe to spend`, `mindful spending`, `adhd budget`, `50 30 20 tracker`, `loud budgeting`.

---

## 7. Analytics Taxonomy, KPI Tree & 90-Day Experiment Backlog

### North Star & Guardrail Metrics
- **North Star Metric:** **Weekly Active Rescuers (WAR)** — % of weekly active users who either log ≥4 days OR park/resolve ≥1 Vault item.
- **Value Metric:** Cumulative Dollars Rescued per Active User (Target: `≥$150/month`).
- **Retention Guardrails:** D1 `≥55%`, D7 `≥32%`, D30 `≥20%`, App Store Rating `≥4.7★`.
- **Monetization Guardrails:** Onboarding Completion `≥72%`, S1 Trial Start `≥15%`, Refund Rate `<2.5%`.

### Core Telemetry Events (Zero-PII, Privacy-First)
- `onboarding_started`, `onboarding_step_completed (step_id)`, `leak_calculated (bucket_tier)`, `pledge_signed`, `onboarding_completed`
- `paywall_viewed (surface, variant)`, `trial_started (plan_id)`, `paywall_dismissed`, `downsell_converted`
- `expense_logged (capture_source: widget|quick_chip|manual, intent: need|want, trigger)`
- `vault_item_added (source: share_sheet|in_app, duration_hrs)`, `vault_item_resolved (outcome: skipped|bought)`, `vault_buddy_invited`
- `winddown_checkin_completed (is_no_spend_day, streak_count)`, `rescue_receipt_shared (channel)`

### First 90 Days A/B Testing Roadmap
| Priority | Experiment | Hypothesis | Primary Metric |
| :---: | :--- | :--- | :--- |
| **1** | **Paywall Copy:** *Dollar ROI* ("Save $2,160/yr") vs. *Emotional Peace* ("Zero-guilt spending") | Concrete annualized dollar framing beats abstract wellness copy by +20% | S1 Trial Start Rate |
| **2** | **Trial Length:** 7-Day Free Trial vs. 14-Day Free Trial (with Day-5/12 reminder) | 7-day matches urgency of first Vault rescues without delaying feedback loop | Trial-to-Paid Net LTV |
| **3** | **Default Vault Timer:** 24h vs. 48h vs. "Sleep On It (Until 9 AM)" | "Sleep On It" triggers higher evening Vault additions for late-night scrollers | Vault Items Added / User |
| **4** | **Onboarding Order:** Interactive Vault Sim *before* Paywall vs. *after* Paywall | Experiencing a simulated $120 win right before the paywall lifts trial start +15% | Onboarding → Trial % |
| **5** | **Evening Wind-Down Time:** Default 8:30 PM vs. User-Picked Check-In Time | User-chosen reminder time lifts D14 retention by +18% | D14 Retention |

---

## 8. Compliance, Privacy & App Store Risk Mitigation
- **Apple Guideline 3.1.2 (Subscriptions):** Clear, unambiguous display of price, billing frequency, auto-renewal terms, and 1-tap Manage/Cancel link on every paywall; Restore Purchases button always visible.
- **Privacy Nutrition Label:** Zero bank credentials, zero selling of financial data, local-first storage by default, optional end-to-end encrypted cloud backup in Pro.
- **Disclaimer:** Clear in-app note that MindSpend is a personal habit & budgeting tool, not licensed financial or investment advice.
