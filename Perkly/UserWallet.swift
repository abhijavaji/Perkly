//
//  UserWallet.swift
//  Perkly
//

import Foundation
import SwiftData

/// The set of cards a user owns, identified by `CreditCard.name`.
/// `CreditCard` is a plain struct with no stable identifier suitable for
/// cross-referencing from SwiftData, so card name is used as the join key.
@Model
final class UserWallet {
    var ownedCardNames: [String]

    init(ownedCardNames: [String] = []) {
        self.ownedCardNames = ownedCardNames
    }
}
