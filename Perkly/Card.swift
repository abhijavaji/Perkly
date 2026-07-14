//
//  Card.swift
//  Perkly
//

import Foundation

// MARK: - Card Network

enum CardNetwork: String, Codable, CaseIterable {
    case visa = "Visa"
    case mastercard = "Mastercard"
    case amex = "American Express"
}

// MARK: - Rewards Currency

/// The loyalty currency a card's earnings are denominated in.
enum RewardsCurrency: String, Codable, CaseIterable {
    case aeroplan = "Aeroplan"
    case scenePlus = "Scene+"
    case membershipRewards = "American Express Membership Rewards"
    case pcOptimum = "PC Optimum"
    case cashBack = "Cash Back"
    case tdRewards = "TD Rewards"
    case rbcRewards = "RBC Rewards"
    case cibcAventura = "CIBC Aventura Points"
    case bmoRewards = "BMO Rewards"
    case westjetRewards = "WestJet Rewards"
    case triangleRewards = "Canadian Tire Triangle Rewards"
}

// MARK: - Spending Category

/// Purchase categories used to look up a card's earn rate.
enum SpendingCategory: String, Codable, CaseIterable, Identifiable {
    case groceries
    case dining
    case gas
    case travel
    case drugstore
    case streaming
    case base

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .groceries: return "Groceries"
        case .dining: return "Dining & Restaurants"
        case .gas: return "Gas"
        case .travel: return "Travel"
        case .drugstore: return "Drugstore"
        case .streaming: return "Streaming"
        case .base: return "Everything Else"
        }
    }
}

// MARK: - Redemption Style

/// How a user intends to redeem their points, which determines which of a
/// currency's two CPP values (`PointValuation.cashCPP` vs `pointsCPP`) applies.
enum RedemptionStyle: String, Codable, CaseIterable {
    /// The guaranteed baseline: cash back, statement credit, or a program's fixed low-effort redemption.
    case cash = "Cash / Statement Credit"
    /// The best-case value from redeeming for maximum value — transfer partners, sweet-spot flight bookings, etc.
    case points = "Points & Miles"

    var displayName: String {
        switch self {
        case .cash: return "Cash"
        case .points: return "Points"
        }
    }
}

// MARK: - Earn Rates

/// A card's earn rate per dollar spent, broken out by category.
///
/// Rates are expressed as reward units per dollar spent (e.g., 4 points per
/// dollar, or 2 for a 2% cash back card) rather than dollars, so they can be
/// combined with `pointValueCPP` to compute a dollar value regardless of the
/// card's rewards currency.
struct EarnRates: Codable, Equatable {
    var groceries: Double
    var dining: Double
    var gas: Double
    var travel: Double
    var drugstore: Double
    var streaming: Double
    var base: Double

    func rate(for category: SpendingCategory) -> Double {
        switch category {
        case .groceries: return groceries
        case .dining: return dining
        case .gas: return gas
        case .travel: return travel
        case .drugstore: return drugstore
        case .streaming: return streaming
        case .base: return base
        }
    }
}

// MARK: - Point Valuation

/// The cash value of one point in a card's rewards currency, in cents, under
/// each redemption style. Fixed-value currencies (cash back, PC Optimum,
/// Scene+) typically use the same figure for both.
struct PointValuation: Codable, Equatable {
    /// Value per point redeemed for cash, a statement credit, or a fixed baseline rate.
    var cashCPP: Double
    /// Value per point redeemed for maximum value (transfer partners, sweet-spot bookings, etc.).
    var pointsCPP: Double

    func cpp(for style: RedemptionStyle) -> Double {
        switch style {
        case .cash: return cashCPP
        case .points: return pointsCPP
        }
    }
}

// MARK: - Card Benefit

struct CardBenefit: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var details: String?

    init(id: UUID = UUID(), name: String, details: String? = nil) {
        self.id = id
        self.name = name
        self.details = details
    }
}

// MARK: - Credit Card

struct CreditCard: Identifiable, Codable, Equatable {
    let id: UUID
    var issuer: String
    var name: String
    var network: CardNetwork
    var annualFee: Double
    var rewardsCurrency: RewardsCurrency
    var earnRates: EarnRates
    var pointValuation: PointValuation
    var benefits: [CardBenefit]

    init(
        id: UUID = UUID(),
        issuer: String,
        name: String,
        network: CardNetwork,
        annualFee: Double,
        rewardsCurrency: RewardsCurrency,
        earnRates: EarnRates,
        pointValuation: PointValuation,
        benefits: [CardBenefit] = []
    ) {
        self.id = id
        self.issuer = issuer
        self.name = name
        self.network = network
        self.annualFee = annualFee
        self.rewardsCurrency = rewardsCurrency
        self.earnRates = earnRates
        self.pointValuation = pointValuation
        self.benefits = benefits
    }

    /// Estimated value earned per dollar spent in a given category, in cents, for a given redemption style.
    func estimatedValue(for category: SpendingCategory, redemptionStyle: RedemptionStyle) -> Double {
        earnRates.rate(for: category) * pointValuation.cpp(for: redemptionStyle)
    }
}
