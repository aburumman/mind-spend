# MindSpend: Onboarding, Product Introduction & How-To Guides

**Philosophy:** Financial apps usually feel like visiting a strict accountant. MindSpend is designed to feel like a supportive, non-judgmental friend sitting next to you who high-fives you when you save money.

---

## 1. Multi-Step Conversational Onboarding Flow

Traditional onboarding asks for bank credentials or income numbers in Step 1, triggering anxiety and drop-off.  
MindSpend uses **Progressive Disclosure & Cognitive Anchoring**: we uncover the emotional *why* before touching single-dollar figures.

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant App as MindSpend
    User->>App: Opens App for the first time
    App-->>User: Screen 1: Empathy Hook ("Ever regret late-night buys?")
    User->>App: Selects "Yes, all the time" or "Sometimes"
    App-->>User: Screen 2: Discovery ("What's your primary goal?")
    User->>App: Chooses "Stop impulsive online buys & save more"
    App-->>User: Screen 3: The 'Safe-to-Spend' Setup (Only 2 quick questions)
    User->>App: Enters monthly spending goal & rent/bills
    App-->>User: Screen 4: Interactive Micro-Tutorial (Try 24h Vault with $0 risk)
    User->>App: Completes 5-second simulated impulse pause
    App-->>User: Confetti! "You're all set. Meet your Daily Allowance."
```

### Onboarding Screen-by-Screen Copy & Visual Design

````carousel
```text
┌──────────────────────────────────────────┐
│ 9:41                             🔋 100% │
│                                          │
│              🌿 MindSpend                │
│                                          │
│        Budgeting without the guilt.      │
│                                          │
│                (  ◠‿◠  )                 │
│              ┌───────────┐               │
│              │ 🛡️ +$140  │               │
│              └───────────┘               │
│                                          │
│   Most budgeting apps make you feel bad  │
│   about the money you already spent.     │
│                                          │
│   We help you pause *before* you swipe,  │
│   so you can enjoy your money guilt-free.│
│                                          │
│   ┌────────────────────────────────────┐ │
│   │           Let's begin ✨           │ │
│   └────────────────────────────────────┘ │
│          Already have an account?        │
└──────────────────────────────────────────┘
```
<!-- slide -->
```text
┌──────────────────────────────────────────┐
│ 9:41                             Step 1/3│
│ ───●──────────                           │
│                                          │
│  What's your biggest money headache?     │
│                                          │
│  Pick the one that hits closest to home: │
│                                          │
│ ┌──────────────────────────────────────┐ │
│ │ 🛒 "I buy random stuff when bored"   │ │
│ └──────────────────────────────────────┘ │
│ ┌──────────────────────────────────────┐ │
│ │ 🍔 "Food delivery & coffee add up"   │ │
│ └──────────────────────────────────────┘ │
│ ┌──────────────────────────────────────┐ │
│ │ 😵 "I hate tracking 50 categories"   │ │
│ └──────────────────────────────────────┘ │
│ ┌──────────────────────────────────────┐ │
│ │ 🏖️ "I want to save for a trip/goal"   │ │
│ └──────────────────────────────────────┘ │
│                                          │
│ ┌────────────────────────────────────┐   │
│ │              Continue              │   │
│ └────────────────────────────────────┘   │
└──────────────────────────────────────────┘
```
<!-- slide -->
```text
┌──────────────────────────────────────────┐
│ 9:41                             Step 2/3│
│ ───────●──────                           │
│                                          │
│  Let's find your "Daily Safe-to-Spend"   │
│                                          │
│  No bank login required. Just estimate:  │
│                                          │
│  1. What is your monthly take-home pay?  │
│     [ $ 3,800 / month               ]    │
│                                          │
│  2. Fixed monthly bills (Rent, debts)?   │
│     [ $ 2,200 / month               ]    │
│                                          │
│  3. How much would you LOVE to save?     │
│     [ $   400 / month               ]    │
│                                          │
│ ┌──────────────────────────────────────┐ │
│ │ ✨ Your Daily Safe-to-Spend will be: │ │
│ │        $40.00 / day for 'Wants'      │ │
│ └──────────────────────────────────────┘ │
│                                          │
│ ┌────────────────────────────────────┐   │
│ │          Looks perfect! 👍         │   │
│ └────────────────────────────────────┘   │
└──────────────────────────────────────────┘
```
<!-- slide -->
```text
┌──────────────────────────────────────────┐
│ 9:41                             Step 3/3│
│ ───────────●──                           │
│                                          │
│  Try the 24-Hour Vault in 5 Seconds!     │
│                                          │
│  Imagine you just saw a cool pair of     │
│  $75 sneakers online... 👟               │
│                                          │
│  Instead of opening Apple Pay right now, │
│  tap the button below to 'Park' them:    │
│                                          │
│  ┌────────────────────────────────────┐  │
│  │     ⏳ Park in Vault for 24h       │  │
│  └────────────────────────────────────┘  │
│                                          │
│  💡 Fun fact: 78% of people realize      │
│  they didn't actually want the item      │
│  once the 24 hours expire.               │
└──────────────────────────────────────────┘
```
````

---

## 2. Friendly "How-To" Guides & User Knowledge Base

### Guide A: How Does "Daily Safe-to-Spend" Work?
* **The Problem:** When you look at your bank balance and see `$1,800`, your brain tricks you into thinking you're rich today. But rent and groceries still need to come out!
* **The MindSpend Way:**  
  Every morning, MindSpend calculates:
  $$\text{Daily Safe-to-Spend} = \frac{\text{Remaining Discretionary Money}}{\text{Days Left in the Month}}$$
* **Friendly Rule:**
  - If you spend **less** today: tomorrow's allowance gets bigger! 🎉
  - If you splurge on a nice dinner: no shame, no angry alerts. MindSpend just smooths out the remaining days so you stay relaxed.

### Guide B: How to Use the "Cooling-Off Vault" to Save Hundreds
1. **Spot the temptation:** Browsing late at night? Added something to an online cart?
2. **Put it in the Vault:** Open MindSpend $\rightarrow$ tap **Vault** $\rightarrow$ type the item and price.
3. **Close the browser tab:** Go to sleep or do something fun.
4. **The 24h Celebration:** Tomorrow, when the notification rings:
   - If the impulse is gone: tap **"Skip & Save"**. We add those dollars to your **Impulse Shield Trophy**, boosting your habit streak!
   - If you still genuinely love it: buy it! It was an intentional choice, not an impulse.

### Guide C: The "Need vs. Want" Rule of Thumb
* **Need (🥖 Essential):** Would you face severe consequences in 7 days without it? (Groceries, medicine, rent, commute).
* **Want (⭐ Discretionary):** Does it bring comfort, entertainment, or status? (Restaurant meals, new gadgets, coffee runs, subscription upgrades).
* *Note: MindSpend never judges 'Wants'! Life is meant to be enjoyed—we just make sure you pick the 'Wants' that actually bring you happiness.*

---

## 3. Empty States & Delight Micro-Moments

* **Empty Vault Screen:**
  - *Illustration:* A cozy sleeping shield or piggy bank relaxing in a hammock.
  - *Copy:* *"Your vault is empty! Next time an impulse buy tempts you online, park it here and let the timer do the heavy lifting."*
* **After Tapping "Skip & Save":**
  - *Haptic feedback + Confetti burst*
  - *Copy:* *"Boom! You just kept $85 in your pocket. That's money towards your Hawaii trip! 🌴"*
* **Hitting a 7-Day Mindful Streak:**
  - *Unlockable Badge:* *"Impulse Master Shield 🛡️"*
  - *Share prompt:* *"Share your 7-day streak to Instagram Story (Zero dollar numbers shown, just pure bragging rights!)."*
