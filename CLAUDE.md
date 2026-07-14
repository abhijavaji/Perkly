# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Perkly is a Canadian-first credit card rewards optimization app for iOS, built with SwiftUI. It helps users figure out which of their credit cards to use for a given purchase to maximize rewards value.

## Core Value Proposition

Canadians commonly hold several rewards credit cards, each with different category bonuses and reward currencies (points, miles, cash back) that aren't directly comparable. Perkly normalizes all of them onto a common cents-per-dollar basis so it can tell a user, purchase by purchase, which card in their wallet earns the most value.

---

## Product Decisions

### Target User

Canadians broadly — not just points hobbyists. The primary user is a casual cardholder who has a couple of rewards cards but doesn't want to think hard about which one to use for a given purchase; Perkly should make the optimal choice obvious without requiring the user to understand the underlying points math.

### App Name

**Perkly.** Chosen over the alternative **PointsNorth** for being catchier and for not boxing the product into a Canada-only identity — leaves room for the app to expand beyond Canada later without a rename.

### Competitive Positioning

Positioned to fill the gap left by **MaxRewards** and **CardPointers**, both of which are US-first and poorly support Canadian banks and rewards programs (Aeroplan, Scene+, PC Optimum, the Big 5 banks' own currencies, etc.). Perkly's Canadian-first card catalogue and rewards-currency modeling are a direct response to that gap.

### Key UX Principles

TBD — no UI has been designed or built yet. All work so far is the underlying data model and recommendation logic (see below).

### Onboarding Flow

Partially decided:

- **Redemption style** (`RedemptionStyle`: cash/statement credit vs. points/miles) is planned as an onboarding question — discussed as becoming part of "a curated set of questions to set up their profile up front," but the actual question flow/copy hasn't been designed.
- Which cards the user owns ("their wallet") will presumably also need to be captured up front, since the optimizer needs a card list to compare — but this hasn't been explicitly discussed or modeled yet. For MVP this will be **manual card entry**; automatic detection via open banking transaction sync (CDBA Phase 1) is a Phase 2 feature, not part of onboarding v1 (see Feature Decisions Log).
- What's the minimum viable onboarding, what's asked vs. inferred, and what order questions come in are otherwise still TBD.

### User Preferences / Profile

- **Redemption style** — modeled in code (`RedemptionStyle` in `Card.swift`) but not yet backed by any real profile or persistence. `CardOptimizer.rank`/`bestCard` accept it as a parameter defaulting to `.cash`, which is an explicit placeholder standing in for "the user hasn't told us their preference yet." This default should be replaced once onboarding/profile storage exists.
- No other user-level settings exist yet (no wallet/card-ownership storage, no spending profile). TBD.

### Feature Decisions Log

| Decision | What we chose | Why |
|---|---|---|
| Earn rate units | Rates are stored as reward units per dollar spent (points, or percent for cash back) rather than dollars | Lets a single CPP (cents-per-point) conversion normalize every currency onto the same footing, regardless of whether the card earns points or cash back |
| Split point valuation | `PointValuation` has two fields — `cashCPP` (guaranteed baseline) and `pointsCPP` (best-case transfer/sweet-spot value) — instead of one CPP per currency | A single "best-case" CPP made aspirational-transfer cards (e.g. Amex Cobalt) dominate nearly every category unrealistically, since most users don't redeem optimally. Splitting lets recommendations reflect how the user actually intends to redeem |
| Optimizer's default redemption style | `.cash` | Conservative default until onboarding/profile exists to capture the user's real preference |
| Annual fee excluded from per-purchase ranking | `CardOptimizer` ignores annual fee except as a tiebreaker | Annual fee is a sunk cost once a card is already held — it shouldn't influence which *owned* card to use for a given purchase. (A separate "is this card worth keeping" analysis, which *would* need to amortize the fee, doesn't exist yet) |
| CIBC Dividend Visa Infinite's currency | Modeled as `.cashBack`, not `.cibcAventura` | Dividend is CIBC's cash-back card line, distinct from their separate Aventura points line |
| TD Aeroplan Visa Infinite's currency | Modeled as `.aeroplan`, not `.tdRewards` | It's a co-branded card that earns Aeroplan points directly, not TD's generic TD Rewards currency |
| Amex Cobalt's rewards currency | Mapped to `.membershipRewards`; no separate "Cobalt" currency case exists | The Cobalt card earns Membership Rewards points — "Cobalt" is the card name, not a distinct loyalty currency |
| Card benefits | Modeled as a name + optional free-text details string only (no dollar values, categories, or icons) | Keeps the model simple and avoids asserting specific benefit amounts that weren't independently verified |
| Transaction sync for MVP | Manual card entry only. CDBA (Consumer-Driven Banking Act) Phase 1 open banking transaction sync is explicitly planned as a **Phase 2** feature, after MVP ships | Avoids blocking launch on an open banking integration; lets v1 ship on manual entry and layer in automatic sync later |

---

## Screens & Navigation

### Screen Map

TBD. No screens have been built yet — `ContentView.swift` is still the unmodified Xcode template (SwiftData `Item` list). A "pick a category → see the best card" screen was proposed as the next step but not yet built.

### Screen Decisions

TBD.

---

## Data Model

All domain types are plain Swift structs/enums in `Perkly/Card.swift` — not SwiftData `@Model` types, no persistence yet.

### Key Types

- **`CreditCard`** — the core entity: `issuer`, `name`, `network` (`CardNetwork`), `annualFee`, `rewardsCurrency` (`RewardsCurrency`), `earnRates` (`EarnRates`), `pointValuation` (`PointValuation`), `benefits` (`[CardBenefit]`). Has `estimatedValue(for:redemptionStyle:)`, which computes `earnRates.rate(for: category) * pointValuation.cpp(for: redemptionStyle)` — cents of value per dollar spent.
- **`CardNetwork`** — `.visa` / `.mastercard` / `.amex`.
- **`RewardsCurrency`** — fixed enum of Canadian loyalty currencies covered so far: Aeroplan, Scene+, American Express Membership Rewards, PC Optimum, Cash Back, TD Rewards, RBC Rewards, CIBC Aventura Points, BMO Rewards, WestJet Rewards, Canadian Tire Triangle Rewards.
- **`SpendingCategory`** — `.groceries`, `.dining`, `.gas`, `.travel`, `.drugstore`, `.streaming`, `.base` (everything else).
- **`EarnRates`** — one rate per `SpendingCategory`, plus `rate(for:)` for programmatic lookup.
- **`PointValuation`** — `cashCPP` and `pointsCPP` (cents per point under each redemption assumption), plus `cpp(for:)` to select the right one for a `RedemptionStyle`.
- **`RedemptionStyle`** — `.cash` (guaranteed baseline: cash back/statement credit/fixed redemption) or `.points` (best-case: transfer partners/sweet-spot bookings).
- **`CardBenefit`** — `name` + optional `details` string, `Identifiable`.

Recommendation logic lives separately in **`CardOptimizer.swift`**:
- `rank(for:redemptionStyle:from:)` — sorts a set of cards best-to-worst by `estimatedValue(for:redemptionStyle:)` for a category, breaking ties by lower annual fee.
- `bestCard(for:redemptionStyle:from:)` — returns the top result of `rank`.

### What's Persisted vs. In-Memory

Everything in the card domain is currently **in-memory only** (plain structs, no `@Model`, no `ModelContainer` registration). The app's only SwiftData persistence is the stock template's `Item` model (`Item.swift`), which is unrelated to the card domain and still wired into `PerklyApp.swift`'s `ModelContainer`. There is no persisted user wallet, profile, or redemption-style preference yet.

### Seed Data

`CardCatalogue.swift` defines `CardCatalogue.allCards`, 7 real Canadian cards as `static let` extensions on `CreditCard`:

| Card | Fee | Currency | Bonus categories (rate) |
|---|---|---|---|
| American Express Cobalt Card | $155.88 | Membership Rewards | 5x groceries/dining, 3x streaming, 2x gas/travel |
| TD Aeroplan Visa Infinite Card | $139 | Aeroplan | 1.5x groceries, 1.5x gas |
| Scotiabank Gold American Express | $120 | Scene+ | 6x groceries, 5x dining, 4x streaming, 3x gas |
| RBC Avion Visa Infinite | $120 | RBC Rewards | Flat 1x on everything |
| BMO World Elite Mastercard | $150 | BMO Rewards | 3x dining, 3x travel, 3x streaming |
| CIBC Dividend Visa Infinite | $120 | Cash Back | 4% groceries/gas, 2% dining/travel |
| PC Financial World Mastercard | $0 | PC Optimum | 25 pts/$1 groceries, 30 pts/$1 drugstore |

Earn rates and annual fees reflect each issuer's publicly posted terms at time of writing. CPP values (`cashCPP`/`pointsCPP`) are community-consensus redemption-value estimates, not official issuer figures, and should be data-verified before shipping. All of this drifts over time as issuers change offers — refresh before each release.

---

## Technical Architecture

### Stack

- SwiftUI + SwiftData (SwiftData currently only backs the unused stock `Item` template — the card domain doesn't use it yet)
- Plain Swift structs/enums for the card domain model (see above)
- iOS deployment target: 18.2
- Swift version: 5.0
- Bundle ID: `com.abhijava.Perkly`
- Targets: `Perkly` (app), `PerklyTests` (unit tests, Swift Testing), `PerklyUITests` (UI tests, XCTest)

### Build & Test Commands

No CLI build tooling beyond `xcodebuild` (no Makefile/Fastlane/SwiftPM scripts). Requires the full Xcode app as the active developer directory (`sudo xcode-select -s /Applications/Xcode.app`), not just Command Line Tools.

```bash
# Build for a simulator
xcodebuild -project Perkly.xcodeproj -scheme Perkly -destination 'platform=iOS Simulator,name=iPhone 16' build

# Run all tests (unit + UI)
xcodebuild -project Perkly.xcodeproj -scheme Perkly -destination 'platform=iOS Simulator,name=iPhone 16' test

# Run a single unit test
xcodebuild -project Perkly.xcodeproj -scheme Perkly -destination 'platform=iOS Simulator,name=iPhone 16' test -only-testing:PerklyTests/PerklyTests/example

# Run a single UI test
xcodebuild -project Perkly.xcodeproj -scheme Perkly -destination 'platform=iOS Simulator,name=iPhone 16' test -only-testing:PerklyUITests/PerklyUITests/testExample
```

Alternatively, open `Perkly.xcodeproj` in Xcode and use Cmd+R / Cmd+U.

When only Command Line Tools are available (no `xcodebuild`), typecheck the domain-layer files directly instead — much faster than a full build and doesn't need the simulator:

```bash
swiftc -typecheck Perkly/Card.swift Perkly/CardCatalogue.swift Perkly/CardOptimizer.swift
```

The project uses Xcode 16's synchronized file groups (`PBXFileSystemSynchronizedRootGroup`), so new files dropped into `Perkly/` are picked up by the target automatically — no `project.pbxproj` edits needed when adding files.

`PerklyTests` uses the new **Swift Testing** framework (`import Testing`, `@Test`, `#expect`), not XCTest. `PerklyUITests` uses **XCTest** (`XCTestCase`, `XCUIApplication`) since UI testing APIs aren't yet available in Swift Testing.

### File Structure

```
Perkly/
  PerklyApp.swift       — app entry point, SwiftData ModelContainer setup (stock template)
  ContentView.swift      — root view, stock Item list (stock template, not yet repurposed)
  Item.swift              — stock SwiftData @Model example, unrelated to the card domain
  Card.swift              — card domain types (CreditCard, EarnRates, PointValuation, RedemptionStyle, CardBenefit, CardNetwork, RewardsCurrency, SpendingCategory)
  CardCatalogue.swift     — CardCatalogue.allCards, seed data for 7 real Canadian cards
  CardOptimizer.swift     — CardOptimizer.rank / bestCard, the recommendation logic
PerklyTests/
  PerklyTests.swift       — Swift Testing unit tests (stub, no card-domain tests yet)
PerklyUITests/
  PerklyUITests.swift     — XCTest UI tests (stub, unmodified template)
```

---

## Out of Scope (for now)

- Any UI beyond the stock template — explicitly deferred while the data model and optimizer were built
- SwiftData persistence for the card domain (catalogue, user wallet, profile/preferences)
- Onboarding flow implementation (question design, UI, storage)
- A "should I keep this card" fee-amortization calculator — distinct from the per-purchase optimizer, and explicitly called out as unbuilt
- Cards beyond the initial 7 (e.g. Tangerine, Simplii, National Bank, WestJet Mastercard) — deferred by request ("maybe we can do that later")
- Merchant-specific or sub-category bonus rates (e.g. PC Optimum's Loblaw-banner-only grocery bonus, Amex Cobalt's Air Canada-specific rate) — the model supports one rate per broad `SpendingCategory`, not merchant-level carve-outs
- Non-Canadian cards/issuers

---

## Open Questions

- How should a user's "wallet" (which cards they actually own) be modeled and persisted? Needed before the optimizer can operate on anything other than the full catalogue.
- Should `PointValuation`'s CPP figures be verified against official/current sources before shipping, or are community-consensus estimates acceptable for v1?
- Should the earn-rate model eventually support merchant- or sub-category-level bonuses, or is one rate per broad category (current design) sufficient long-term?
- What onboarding questions are needed beyond redemption style — e.g., which cards they hold, income/eligibility for card recommendations, spending habits?
- How will a fee-amortized "is this card worth keeping" feature be designed, given the current optimizer explicitly ignores annual fee for the per-purchase decision?
- Should `RewardsCurrency` stay a fixed enum, or become extensible (e.g. an `.other(String)` case) as more issuers/cards are added?
