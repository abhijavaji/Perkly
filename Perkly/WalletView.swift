//
//  WalletView.swift
//  Perkly
//

import SwiftUI
import SwiftData

struct WalletView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var wallets: [UserWallet]

    private var ownedNames: [String] {
        wallets.first?.ownedCardNames ?? []
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                header

                List {
                    ForEach(CardCatalogue.allCards) { card in
                        WalletCardRow(card: card, isOwned: isOwned(card), onToggle: { toggle(card) })
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .background(Color.perklyBackground.ignoresSafeArea())
            .navigationTitle("My Wallet")
        }
    }

    private var header: some View {
        Text("\(ownedNames.count) \(ownedNames.count == 1 ? "card" : "cards") in your wallet")
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundStyle(Color.perklyTextSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 4)
    }

    private func isOwned(_ card: CreditCard) -> Bool {
        ownedNames.contains(card.name)
    }

    private func toggle(_ card: CreditCard) {
        let wallet = wallets.first ?? {
            let newWallet = UserWallet()
            modelContext.insert(newWallet)
            return newWallet
        }()

        if let index = wallet.ownedCardNames.firstIndex(of: card.name) {
            wallet.ownedCardNames.remove(at: index)
        } else {
            wallet.ownedCardNames.append(card.name)
        }
    }
}

private struct WalletCardRow: View {
    let card: CreditCard
    let isOwned: Bool
    let onToggle: () -> Void

    var body: some View {
        NavigationLink {
            CardDetailView(card: card)
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(card.issuer.uppercased())
                            .font(.caption2)
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.perklyTextSecondary)
                        Text(card.name)
                            .font(.headline)
                            .foregroundStyle(Color.perklyTextPrimary)
                    }

                    Spacer(minLength: 8)

                    Button(action: onToggle) {
                        Image(systemName: isOwned ? "checkmark.circle.fill" : "circle")
                            .font(.title2)
                            .foregroundStyle(isOwned ? Color.perklyAccent : Color.perklyTextSecondary.opacity(0.5))
                    }
                    .buttonStyle(.borderless)
                }

                HStack {
                    Spacer()
                    Text(card.annualFee == 0 ? "No annual fee" : "\(card.annualFee.formatted(.currency(code: "CAD")))/yr")
                        .font(.caption)
                        .foregroundStyle(Color.perklyTextSecondary)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.plain)
        .perklyCardTile()
        .opacity(isOwned ? 1.0 : 0.6)
    }
}

#Preview {
    WalletView()
        .modelContainer(for: UserWallet.self, inMemory: true)
}
