//
//  RecommendationView.swift
//  Perkly
//

import SwiftUI
import SwiftData

struct RecommendationView: View {
    @Query private var wallets: [UserWallet]
    @State private var selectedCategory: SpendingCategory = .groceries
    @State private var redemptionStyle: RedemptionStyle = .cash

    private var ownedCards: [CreditCard] {
        guard let ownedNames = wallets.first?.ownedCardNames else { return [] }
        return CardCatalogue.allCards.filter { ownedNames.contains($0.name) }
    }

    private var rankedCards: [CreditCard] {
        CardOptimizer.rank(for: selectedCategory, redemptionStyle: redemptionStyle, from: ownedCards)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    categoryChips
                    redemptionStylePicker

                    if let best = rankedCards.first {
                        bestCardTile(best)
                        rankedList
                    } else {
                        emptyState
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .background(Color.perklyBackground.ignoresSafeArea())
            .navigationTitle("Perkly")
        }
    }

    // MARK: - Category chips

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(SpendingCategory.allCases) { category in
                    categoryChip(category)
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func categoryChip(_ category: SpendingCategory) -> some View {
        let isSelected = category == selectedCategory
        return Text(category.displayName)
            .font(.subheadline)
            .fontWeight(isSelected ? .semibold : .regular)
            .foregroundStyle(isSelected ? .white : Color.perklyTextPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Capsule().fill(isSelected ? Color.perklyAccent : Color.perklyCardSurface))
            .overlay(Capsule().stroke(Color.perklyTextSecondary.opacity(isSelected ? 0 : 0.25), lineWidth: 1))
            .onTapGesture {
                withAnimation(.snappy(duration: 0.25)) {
                    selectedCategory = category
                }
            }
    }

    private var redemptionStylePicker: some View {
        Picker("Redemption Style", selection: $redemptionStyle) {
            ForEach(RedemptionStyle.allCases, id: \.self) { style in
                Text(style.displayName).tag(style)
            }
        }
        .pickerStyle(.segmented)
    }

    // MARK: - Best card hero

    private func bestCardTile(_ best: CreditCard) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("BEST CARD")
                .font(.caption)
                .fontWeight(.bold)
                .tracking(0.5)
                .foregroundStyle(.white.opacity(0.85))
            Text(best.name)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.white)
            Text("\(formattedRate(best)) per dollar spent")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.9))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color.perklyAccent, Color.perklyAccent.opacity(0.7)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: Color.perklyAccent.opacity(0.35), radius: 14, x: 0, y: 8)
    }

    // MARK: - Ranked list

    private var rankedList: some View {
        VStack(spacing: 0) {
            ForEach(Array(rankedCards.enumerated()), id: \.element.id) { index, card in
                NavigationLink {
                    CardDetailView(card: card)
                } label: {
                    HStack {
                        Text(card.name)
                            .foregroundStyle(Color.perklyTextPrimary)
                        Spacer()
                        Text(formattedRate(card))
                            .fontWeight(index == 0 ? .semibold : .regular)
                            .foregroundStyle(index == 0 ? Color.perklyAccent : Color.perklyTextSecondary)
                    }
                    .padding(.vertical, 14)
                    .padding(.horizontal, 16)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if index < rankedCards.count - 1 {
                    Divider().padding(.leading, 16)
                }
            }
        }
        .perklyCardTile()
    }

    // MARK: - Empty state

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "wallet.pass")
                .font(.largeTitle)
                .foregroundStyle(Color.perklyTextSecondary)
            Text("Add cards in My Wallet to get started.")
                .font(.subheadline)
                .foregroundStyle(Color.perklyTextSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(32)
        .perklyCardTile()
    }

    private func formattedRate(_ card: CreditCard) -> String {
        let cents = card.estimatedValue(for: selectedCategory, redemptionStyle: redemptionStyle)
        return String(format: "%.1f¢/$", cents)
    }
}

#Preview {
    RecommendationView()
        .modelContainer(for: UserWallet.self, inMemory: true)
}
