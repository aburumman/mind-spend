# Product Requirements Document (PRD): MindSpend (HabitLedger)

**Document Status:** Approved / In Execution  
**Target Release:** Q1 MVP  
**Product Category:** Behavioral Personal Finance & Habit Transformation  
**Platforms:** Mobile (iOS & Android via Flutter)  
**Author:** Product & Engineering Team  

---

## 1. Executive Summary & Vision Statement

### Vision
To empower millions of people to escape impulsive, autopilot consumerism and achieve lasting financial peace of mind through mindful spending psychology, micro-habits, and friction-by-design.

### The Core Problem
Traditional budgeting apps (Mint successors, YNAB, generic spreadsheet trackers) fail 80% of everyday users because they are:
1. **Post-Mortem & Punitive:** They notify you after money is already spent ("You exceeded your restaurant budget by $65"). This induces shame rather than behavioral change.
2. **High-Effort, Low-Reward:** Tedious manual categorization across 30+ micro-categories leads to user churn by week two.
3. **Disconnected from Human Psychology:** Humans do not think in "30-day aggregate buckets." They make emotional, impulsive micro-decisions in the moment (stress, boredom, peer pressure).

### Value Proposition ("Why MindSpend?")
* **Proactive over Reactive:** A real-time **Daily Safe-to-Spend** number that adapts every morning.
* **Friction by Design:** The **24h Cooling-Off Vault** intercepts impulse buying at the exact point of temptation.
* **Emotional Self-Awareness:** Simple 1-tap **Need vs. Want** and mood tagging that reveals *why* you overspend without judgment.
* **Positive Reinforcement:** Users celebrate money saved from resisted impulses with habit streaks and tangible victory metrics.

---

## 2. Target Personas & User Archetypes

### Persona 1: "Impulsive Maya" (Primary Persona)
* **Demographics:** 26-year-old marketing specialist, earns $62k/year.
* **Behaviors:** Browses Instagram/Amazon late at night when bored or stressed; frequently buys $20–$80 gadgets, cosmetics, and takeout.
* **Pain Point:** "I make decent money, but at the end of the month my account is nearly empty and I don't know where it went."
* **Win Condition:** Stopping 3-4 impulse purchases per month saves her $250+, immediately justifying a premium subscription.

### Persona 2: "Overwhelmed Alex" (Secondary Persona)
* **Demographics:** 33-year-old software designer, dual-income household.
* **Behaviors:** Tried YNAB and Copilot, but hated spending 45 minutes every Sunday reconciling bank statements.
* **Pain Point:** "Budgeting apps feel like doing unpaid bookkeeping after working 40 hours."
* **Win Condition:** Wants a single daily figure: *"Can I buy a fancy lunch today without feeling guilty?"*

---

## 3. Product Principles & Behavioral Economics Foundation

1. **Cognitive Ease (The Rule of One Number):** Instead of showing 15 progress bars for groceries, utilities, gym, and hobbies, reduce decision fatigue to **Today's Safe-to-Spend**.
2. **Cooling-Off Effect (Intertemporal Choice):** Neurobiology shows impulse desire diminishes dramatically after 24 hours as the prefrontal cortex overrides amygdala-driven dopamine rushes.
3. **Loss Aversion Turned Inverted:** Reframing skipped impulse buys as direct earnings (*"You just earned $85 by letting the timer expire!"*).
4. **Privacy as a Human Right:** Zero mandatory account creation; local-first storage by default so users trust the app with their sensitive finances.

---

## 4. Comprehensive Feature Specifications

### 4.1. Core Habit Loop (MVP Scope)

| Feature ID | Feature Name | Description | User Story | Priority |
| :--- | :--- | :--- | :--- | :--- |
| **F-01** | **Daily Safe-to-Spend Engine** | Dynamic algorithm computing: `(Monthly Discretionary Budget - Spent) / Days Remaining`. Recalculates dynamically every midnight or transaction. | *As a user, I want to know exactly what I can spend today so I make stress-free daily decisions.* | P0 (Must Have) |
| **F-02** | **Need vs. Want Quick-Tagger** | Instant binary classification on every logged expense with visual haptic feedback. | *As a user, I want to classify if my purchase was essential or luxury with 1 tap.* | P0 (Must Have) |
| **F-03** | **Emotional Trigger Tagging** | Optional 1-tap tags: *⚡ Impulse, 😊 Social, 😴 Tired/Stress, 🎯 Planned, 💼 Routine*. | *As a user, I want to see which emotions trigger my overspending so I can build awareness.* | P0 (Must Have) |
| **F-04** | **24h/48h Cooling-Off Vault** | A holding pen for non-essential items user desires. Live countdown timer. When time expires: **"Skip & Save"** vs **"Buy Mindfully"**. | *As a user, I want a cooling-off timer for impulse items so I stop buying things I forget in a week.* | P0 (Must Have) |
| **F-05** | **Mindful Day Streaks & Vault Victory Total** | Consecutive days under daily allowance; running counter of cumulative money saved from skipped vault items. | *As a user, I want visual validation of my consistency so I stay motivated.* | P0 (Must Have) |
| **F-06** | **Habit Pulse & Trigger Breakdown** | Charts displaying: Need-to-Want Ratio (Target 70/30), Top Emotional Triggers for 'Wants', and Vault Resistance Rate (%). | *As a user, I want visual clarity on my psychological spending triggers.* | P1 (Should Have) |
| **F-07** | **Local-First Secure Storage** | On-device persistence (Encrypted / JSON storage), biometric lock, complete offline support. | *As a user, I want my financial numbers private on my device.* | P0 (Must Have) |

---

## 5. Monetization Strategy: The "Self-Paying" Model

### Core Value Hypothesis
Users will gladly pay **$4.99/month** or **$39.99/year** if the product saves them **$100 to $300 every single month**. MindSpend is marketed not as an expense, but as an **investment with immediate positive ROI**.

```mermaid
flowchart LR
    A["User Joins Free Tier"] --> B["Uses 24h Vault"]
    B --> C["Saves $120 in Month 1"]
    C --> D{"App Shows Value Prompt\n'You saved $120. Unlock Pro for $4.99?'"}
    D --> E["Pro Subscription (High Conversion)"]
```

### Tier Comparison

| Feature | Free Tier (Habit Starter) | MindSpend Pro ($4.99/mo or $39.99/yr) |
| :--- | :--- | :--- |
| **Daily Safe-to-Spend** | ✅ Included | ✅ Included + Smart Weekend Rollover Buffer |
| **Need vs. Want Logging** | ✅ Included | ✅ Included + Custom Emotion Triggers |
| **Cooling-Off Vault** | Up to 3 active items | **Unlimited active items + 48h/72h custom timers** |
| **Vault Savings Tracker** | Total $ saved | Detailed "What You Could Have Bought Instead" stats |
| **Insights & History** | Last 30 days | **All-time trends, PDF export, Year in Review** |
| **Sync & Backup** | Local device only | **Encrypted Cloud Sync (Multi-device iOS/Android)** |
| **Custom Categories** | Standard 8 | **Unlimited custom categories & icons** |
| **Emergency Fund Gamification**| Basic | **Interactive No-Spend Challenges & Badges** |

### Free-to-Paid Conversion Trigger
* **The "Vault ROI Paywall":** When a user successfully taps "Skip & Save" on their 3rd item (saving ~$150+ cumulative), display:  
  > *"You've avoided $150 of impulse purchases so far! MindSpend Pro helps you save even more with unlimited vault items, cloud backup, and deeper insights for less than the cost of one coffee ($4.99/mo)."*

---

## 6. Go-To-Market & User Acquisition (GTM)

### 1. Organic Virality & TikTok / Instagram Reels ("De-influencing")
* **Angle:** The anti-consumerism, "Loud Budgeting", and "De-influencing" trend is booming with Gen Z & Millennials.
* **Content Formats:**
  * Screen recordings of the **24-Hour Cooling-Off Vault** timer: *"I put this $85 TikTok jacket in my cooling-off vault... let's see if I actually buy it tomorrow."*
  * *"How much money I saved this month by letting timers run out."*
* **In-App Shareable Cards:** When user hits a 7-day streak or skips a $100 purchase: One-tap export to Instagram Story: *"MindSpend helped me save $320 this month by pausing impulse buys 🛡️"*.

### 2. ASO (App Store Optimization) Strategy
* **Keywords:** *Habit tracker, impulse spending, mindful budgeting, safe to spend, de-influencing, stop impulse buying, 50-30-20 rule, spend tracker*.
* **Visuals:** Highlight the simple Daily Safe-to-Spend number vs complicated competitors' spreadsheets.

### 3. Community Engagement (Reddit & Twitter/X)
* Target subreddits: `r/frugal`, `r/personalfinance`, `r/ADHD` (impulse control is huge in ADHD communities), `r/anticonsumption`.

---

## 7. Key Success Metrics (KPIs)

* **North Star Metric:** Total Dollars Saved from Resisted Impulses (demonstrating tangible customer value).
* **Activation Rate:** % of new users who log at least 1 expense and add 1 item to the Vault within 48 hours (> 55%).
* **D7 & D30 Retention:** D7 > 40%, D30 > 25% (industry standard for finance is 18%).
* **Impulse Resistance Rate:** % of expired vault items resolved as "Skip & Save" (> 60%).
* **Trial-to-Paid Conversion:** > 8% (driven by concrete ROI proof).
