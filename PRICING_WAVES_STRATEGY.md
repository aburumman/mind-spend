# MindSpend — Founding Wave Pricing Strategy (Milestone Rollout)

**Core Philosophy:** Reward our earliest believers with unbeatable **locked-in-for-life pricing** and generous trials while we validate retention, collect 4.8★ reviews, and ignite word-of-mouth—then step prices up transparently as each user milestone fills.

---

## 1. The 5-Wave Milestone Pricing Ladder (Your Plan + Improvements)

| Wave | User Milestone | Free Trial | Locked Monthly Rate | Smart Annual Option *(Saves Fees & Churn)* | Strategic Purpose |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Wave 1: Genesis Founders** | **Users 1 – 100** | **60 Days** | **$2 / mo** *(locked forever)* | **$19 / yr** *(~$1.58/mo)* | Co-creation feedback, first 50+ 5★ reviews, zero-friction adoption |
| **Wave 2: Early Believers** *(Gap-Fill)* | **Users 101 – 300** | **45 Days*** | **$2.50 / mo** *(locked forever)* | **$24 / yr** *(~$2.00/mo)* | Smooths the jump between User 100 and User 300; maintains FOMO momentum |
| **Wave 3: Growth Pioneers** | **Users 301 – 999** | **40 Days*** | **$3 / mo** *(locked forever)* | **$29 / yr** *(~$2.42/mo)* | Viral word-of-mouth engine; builds social proof toward 1,000 active rescuers |
| **Wave 4: Public Launch** | **Users 1,000 – 4,999** | **30 Days** | **$5 / mo** | **$49 / yr** *(~$4.08/mo)* | Self-sustaining organic + creator revenue; proves $5/mo WTP |
| **Wave 5: Paid-UA Scale** *(Optional Future)* | **Users 5,000+** | **14 – 30 Days** | **$7.99 / mo** *(Pro+ / Duo)* | **$59.99 / yr** *(Duo $79.99/yr)* | Unlocks profitable scaled TikTok/Meta paid UA (`$3–$5 CPI`) while Waves 1–4 keep their grandfathered price forever |

> **\*App Store / Play Store Technical Note:** Stripe Web Checkout supports *any* exact trial length (`60d`, `45d`, `40d`, `30d`). Apple App Store Connect only supports preset durations (`7d`, `14d`, `1 month [30d]`, `2 months [60d]`).
> - **Recommendation:** Run Wave 1–3 Founding Signups through **Stripe Web-to-App** (exact `60d / 45d / 40d` trials + only `2.9%` fee), or map App Store native IAP trials cleanly to `60d → 30d → 30d`.

---

## 2. Five High-Impact Improvements to Your Wave Model

### Improvement 1: Add an Annual Option to Every Wave (Fixes the `$2/mo` Fee Drag)
- **The hidden math trap:** On a `$2.00/mo` charge, Stripe's `$0.30 + 2.9%` fee takes **$0.36 (18%!)** every single month, and Apple's 15–30% cut plus monthly card failures erode retention.
- **The fix:** Present **"Locked $2/mo — or Lock $19/yr (2 Months Free)"** as the default toggle. Stripe's fee on `$19/yr` drops from **18% down to 4.5%**, and you lock in 12 months of upfront cashflow immediately at Day 60.

### Improvement 2: Live "Founding Wave Counter" Scarcity Bar (Converts Window-Shoppers)
- Display a real-time counter on the landing page, web tools, and paywall:
  > **🔥 Wave 1 (Genesis Founders): 74 / 100 Spots Claimed**
  > *Lock in **$2/mo forever** + **60 Days Free**. Only **26 spots left** before price steps up to $2.50/mo!*
- Authentic milestone scarcity lifts Session-1 trial starts by **+25–40%** without fake countdown timers.

### Improvement 3: "Golden Ticket" Founding Invites (Turns Pricing Into Viral Acquisition)
- Give every Wave 1–3 user **3 Golden Tickets** to gift their exact locked-in rate (`$2/mo + 60 days free`) to friends or their Vault Buddy *even after their wave closes*.
- Creates an organic reason to share MindSpend in group chats, Reddit, and TikTok comments (`"I still have 2 Founding $2/mo invites left"`).

### Improvement 4: Prevent 60-Day / 40-Day Trial Amnesia (Savings Proof Checkpoints)
- Long trials (`40–60 days`) can convert *worse* than shorter trials if users forget the value they received before billing kicks in.
- **Automated Trial Trust Choreography:**
  - **Day 7:** *"Week 1 check-in: You've already rescued `$85`! Got 15 seconds to tell us what feature you want next?"* (Co-creation + lock-in)
  - **Day 25:** *"You've rescued `$240` so far! Mind your 5-second App Store review?"* (Builds 4.8★ rating early)
  - **T–3 Days Before Billing:** *"Heads up! Your Founding `$2/mo` rate starts in 3 days—you've already saved `$410` (205x the price!). Cancel in 1 tap anytime."*

### Improvement 5: Keep Early Waves Grandfathered Forever (Zero Backlash + Cult Loyalty)
- Publicly promise: **"Your Wave rate never goes up as long as you stay subscribed."**
- When Wave 4 hits `$5/mo` (and later Wave 5 Pro+ hits `$7.99/mo`), your first 1,000 users become vocal brand defenders because they hold an exclusive `$2–$3/mo` Founder Badge inside the app.

---

## 3. Unit Economics & Revenue Snapshot Across Waves

| Milestone | Active Paid Users *(at ~45% trial→paid)* | Blended Net Monthly Rev | Annualized Run Rate (ARR) | Primary Growth Engine |
| :--- | :---: | :---: | :---: | :--- |
| **End of Wave 1 (100 users)** | ~45–60 Founding Paid | ~$90–$110 / mo | ~$1.2K ARR | Friends, Reddit, ADHD/No-Spend communities, `$0` CAC |
| **End of Wave 2 (300 users)** | ~135–160 Paid | ~$310 / mo | ~$3.7K ARR | Golden Tickets + Vault Buddy App Clip invites |
| **End of Wave 3 (1,000 users)** | ~450–500 Paid | ~$1,250 / mo | ~$15K ARR | 500 Nano-Creators + Monthly Cohort Sprints + 4.8★ ASO |
| **Mid Wave 4 (5,000 users)** | ~2,200 Paid (`$5/mo` / `$49/yr`) | ~$8,800 / mo | ~$105K ARR | Creator Spark Ads + Web Micro-Tools + Organic K-Factor |
| **Wave 5 Scale (25,000 users)** | ~10,000+ Paid (`$5–$7.99/mo`) | ~$48,000+ / mo | **$575K+ ARR** | Profitable Paid UA + Web-to-App Stripe + Duo Expansion |

---

## 4. What Stays Free Forever (Zero-Barrier Entry)
- Even with generous 30–60 day trials, anyone who cancels or skips the trial still keeps **Free Core** (*Daily Safe-to-Spend, Quick-Log Chips, up to 3 active Vault items, 1 Splurge Pass/mo, and Sunday Rescue Receipt*), keeping viral loops (`Receipt` + `Vault Buddy`) running at 100% of your user base.
