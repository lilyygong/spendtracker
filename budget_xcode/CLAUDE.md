# budget_xcode — Claude Project Memory

## What This App Is
A local-first iOS budgeting app for the App Store. SwiftUI + SwiftData, iOS 17+.
No custom backend. All data lives on-device. Optional CloudKit sync via SwiftData.

## Auth Approach
- Sign in with Apple for user identity
- Keychain for local preference/profile persistence  
- SwiftData + CloudKit for data sync across devices
- No custom auth server, no Supabase, no Firebase

## Stack
- SwiftUI (declarative UI)
- SwiftData (local persistence, @Model, @Query)
- Keychain (user identity storage)
- CloudKit (optional sync layer, via SwiftData)
- No third-party dependencies unless explicitly approved

## SwiftData Models
- Category: id (UUID), name, emoji, colorHex, monthlyBudgetCents (Int), isActive, sortOrder
- Transaction: id (UUID), amountCents (Int), note, date, isRecurring, category (relationship)
- UserProfile: id (UUID), appleUserID, displayName, email, createdAt

## Money Rules
- ALL monetary values stored as Int (cents)
- Display only via NumberFormatter with .currency style
- Never use Float or Double for money

## File Conventions
- One SwiftUI View per file
- Every View has a Preview provider using in-memory ModelContainer
- @AppStorage for: hasCompletedOnboarding, lastLaunchMonth, isSignedIn
- No force unwraps, ever
- SF Pro system fonts only
- No hardcoded strings — use constants file

## Design System
- Corner radius: 16pt on cards
- Horizontal padding: 16pt
- Card spacing: 12pt
- Animations: .spring() on progress bars and list insertions
- Colors: neutral background, category colors for identity, green/yellow/red for budget status
- Full Dynamic Type + VoiceOver support

## Screen Order (build sequence)
1. Sign in with Apple screen
2. Onboarding category picker
3. HomeView (3 cards: overview, input, list)
4. Category Breakdown view
5. Settings

## GitHub
- Auto-commit after every meaningful change via GitHub MCP
- Commit message format: [scope] description (e.g. [auth] Add Sign in with Apple flow)
- Branch: main
- Always commit working, compiling code only

## Subagents
Not in use currently. Consider enabling for parallel screen scaffolding in later phases.
```

---

## 🧠 Skills

Create this folder structure inside your project:
```
.claude/
  skills/
    swiftdata-patterns/
      SKILL.md
    budget-ui/
      SKILL.md
    auth-keychain/
      SKILL.md
