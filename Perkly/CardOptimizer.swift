//
//  CardOptimizer.swift
//  Perkly
//

import Foundation

/// Recommends which of a user's cards to use for a purchase.
///
/// This only compares per-dollar earn value for the category — a card's
/// annual fee is a sunk cost once the user already holds it, so it has no
/// bearing on which owned card to swipe for a given purchase. Annual fee
/// only matters for the separate question of whether a card is worth
/// keeping, which isn't something this optimizer answers.
enum CardOptimizer {
    /// Ranks the given cards for a spending category, best value first.
    /// `redemptionStyle` defaults to `.cash` until profile setup exists to capture the user's real preference.
    /// Ties are broken by lower annual fee, since it costs nothing to prefer the cheaper card to hold.
    static func rank(
        for category: SpendingCategory,
        redemptionStyle: RedemptionStyle = .cash,
        from cards: [CreditCard]
    ) -> [CreditCard] {
        cards.sorted { lhs, rhs in
            let lhsValue = lhs.estimatedValue(for: category, redemptionStyle: redemptionStyle)
            let rhsValue = rhs.estimatedValue(for: category, redemptionStyle: redemptionStyle)
            if lhsValue != rhsValue {
                return lhsValue > rhsValue
            }
            return lhs.annualFee < rhs.annualFee
        }
    }

    /// The single best card to use for a purchase in the given category.
    static func bestCard(
        for category: SpendingCategory,
        redemptionStyle: RedemptionStyle = .cash,
        from cards: [CreditCard]
    ) -> CreditCard? {
        rank(for: category, redemptionStyle: redemptionStyle, from: cards).first
    }
}
