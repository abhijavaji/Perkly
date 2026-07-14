//
//  CardCatalogue.swift
//  Perkly
//

import Foundation

/// Seed data for Perkly's v1 launch catalogue of Canadian credit cards.
///
/// Earn rates, annual fees, and point valuations reflect each issuer's
/// publicly posted terms and commonly cited community redemption values.
/// Issuers change offers and fees periodically, so this catalogue should be
/// refreshed against current terms before each release.
enum CardCatalogue {
    static let allCards: [CreditCard] = [
        .amexCobalt,
        .tdAeroplanVisaInfinite,
        .scotiaGoldAmex,
        .rbcAvionVisaInfinite,
        .bmoWorldEliteMastercard,
        .cibcDividendVisaInfinite,
        .pcFinancialWorldMastercard,
    ]
}

extension CreditCard {
    /// 5x eats & drinks (groceries, dining, food delivery), 3x streaming, 2x travel & transit (incl. gas), 1x base.
    static let amexCobalt = CreditCard(
        issuer: "American Express",
        name: "American Express Cobalt Card",
        network: .amex,
        annualFee: 155.88,
        rewardsCurrency: .membershipRewards,
        earnRates: EarnRates(
            groceries: 5,
            dining: 5,
            gas: 2,
            travel: 2,
            drugstore: 1,
            streaming: 3,
            base: 1
        ),
        pointValuation: PointValuation(cashCPP: 1.0, pointsCPP: 2.0),
        benefits: [
            CardBenefit(name: "Travel Emergency Medical Insurance", details: "For the cardholder and family members under 65."),
            CardBenefit(name: "Car Rental Theft & Damage Insurance"),
            CardBenefit(name: "Purchase Protection & Extended Warranty"),
            CardBenefit(name: "No Minimum Income Requirement"),
            CardBenefit(name: "Monthly Billing", details: "Annual fee billed as $12.99/month instead of a lump sum."),
        ]
    )

    /// 1.5x groceries & gas & Air Canada purchases, 1x base.
    static let tdAeroplanVisaInfinite = CreditCard(
        issuer: "TD",
        name: "TD Aeroplan Visa Infinite Card",
        network: .visa,
        annualFee: 139,
        rewardsCurrency: .aeroplan,
        earnRates: EarnRates(
            groceries: 1.5,
            dining: 1,
            gas: 1.5,
            travel: 1,
            drugstore: 1,
            streaming: 1,
            base: 1
        ),
        pointValuation: PointValuation(cashCPP: 1.0, pointsCPP: 1.5),
        benefits: [
            CardBenefit(name: "Free First Checked Bag", details: "For the cardholder and up to 8 companions on Air Canada flights."),
            CardBenefit(name: "Priority Airport Services", details: "Priority check-in, security screening, and boarding on Air Canada flights."),
            CardBenefit(name: "Maple Leaf Lounge Access", details: "One-time access on the day of an eligible Air Canada flight."),
            CardBenefit(name: "Comprehensive Travel Insurance", details: "Trip cancellation/interruption, emergency medical, and car rental coverage."),
            CardBenefit(name: "Visa Infinite Concierge Service"),
        ]
    )

    /// 6x groceries, 5x dining, 4x entertainment/streaming, 3x gas & daily transit, 1x base.
    static let scotiaGoldAmex = CreditCard(
        issuer: "Scotiabank",
        name: "Scotiabank Gold American Express",
        network: .amex,
        annualFee: 120,
        rewardsCurrency: .scenePlus,
        earnRates: EarnRates(
            groceries: 6,
            dining: 5,
            gas: 3,
            travel: 1,
            drugstore: 1,
            streaming: 4,
            base: 1
        ),
        pointValuation: PointValuation(cashCPP: 1.0, pointsCPP: 1.0),
        benefits: [
            CardBenefit(name: "Travel Medical Insurance"),
            CardBenefit(name: "Mobile Device Insurance", details: "When your monthly phone bill is paid with the card."),
            CardBenefit(name: "Purchase Protection & Extended Warranty"),
            CardBenefit(name: "Free Supplementary Card", details: "No annual fee for the first additional cardholder."),
        ]
    )

    /// Flat 1x on all spend — a simple, flexible fixed-value travel card rather than a category-bonus card.
    static let rbcAvionVisaInfinite = CreditCard(
        issuer: "RBC",
        name: "RBC Avion Visa Infinite",
        network: .visa,
        annualFee: 120,
        rewardsCurrency: .rbcRewards,
        earnRates: EarnRates(
            groceries: 1,
            dining: 1,
            gas: 1,
            travel: 1,
            drugstore: 1,
            streaming: 1,
            base: 1
        ),
        pointValuation: PointValuation(cashCPP: 1.0, pointsCPP: 1.7),
        benefits: [
            CardBenefit(name: "Flexible Travel Redemption", details: "Any airline, any seat, any time — no blackout dates."),
            CardBenefit(name: "Comprehensive Travel Insurance", details: "Trip cancellation/interruption, emergency medical, car rental, and flight delay coverage."),
            CardBenefit(name: "Purchase Security & Extended Warranty"),
            CardBenefit(name: "Visa Infinite Concierge Service"),
        ]
    )

    /// 3x travel, dining & entertainment/streaming, 1x base.
    static let bmoWorldEliteMastercard = CreditCard(
        issuer: "BMO",
        name: "BMO World Elite Mastercard",
        network: .mastercard,
        annualFee: 150,
        rewardsCurrency: .bmoRewards,
        earnRates: EarnRates(
            groceries: 1,
            dining: 3,
            gas: 1,
            travel: 3,
            drugstore: 1,
            streaming: 3,
            base: 1
        ),
        pointValuation: PointValuation(cashCPP: 0.7, pointsCPP: 1.0),
        benefits: [
            CardBenefit(name: "Comprehensive Travel Insurance", details: "Emergency medical, trip cancellation/interruption, and car rental coverage."),
            CardBenefit(name: "Discounted Airport Lounge Access", details: "Via Mastercard Airport Experience (LoungeKey)."),
            CardBenefit(name: "Complimentary Boingo Wi-Fi", details: "At over a million hotspots worldwide."),
            CardBenefit(name: "No Preset Spending Limit"),
        ]
    )

    /// Cash back card: 4% gas & groceries, 2% dining & transportation, 1% base.
    static let cibcDividendVisaInfinite = CreditCard(
        issuer: "CIBC",
        name: "CIBC Dividend Visa Infinite",
        network: .visa,
        annualFee: 120,
        rewardsCurrency: .cashBack,
        earnRates: EarnRates(
            groceries: 4,
            dining: 2,
            gas: 4,
            travel: 2,
            drugstore: 1,
            streaming: 1,
            base: 1
        ),
        pointValuation: PointValuation(cashCPP: 1.0, pointsCPP: 1.0),
        benefits: [
            CardBenefit(name: "Travel Emergency Medical Insurance"),
            CardBenefit(name: "Auto Rental Collision & Damage Insurance"),
            CardBenefit(name: "Purchase Protection & Extended Warranty"),
            CardBenefit(name: "Visa Infinite Concierge Service"),
        ]
    )

    /// No-fee card: 30 pts/$1 at Shoppers Drug Mart, 25 pts/$1 at Loblaw banner grocery stores, 10 pts/$1 base.
    /// PC Optimum points are worth $0.001 each (1,000 points = $1), reflected in the low CPP.
    static let pcFinancialWorldMastercard = CreditCard(
        issuer: "PC Financial",
        name: "PC Financial World Mastercard",
        network: .mastercard,
        annualFee: 0,
        rewardsCurrency: .pcOptimum,
        earnRates: EarnRates(
            groceries: 25,
            dining: 10,
            gas: 10,
            travel: 10,
            drugstore: 30,
            streaming: 10,
            base: 10
        ),
        pointValuation: PointValuation(cashCPP: 0.1, pointsCPP: 0.1),
        benefits: [
            CardBenefit(name: "No Annual Fee"),
            CardBenefit(name: "Purchase Protection & Extended Warranty"),
            CardBenefit(name: "PC Optimum Integration", details: "Points can be earned and redeemed directly at checkout in-store."),
        ]
    )
}
