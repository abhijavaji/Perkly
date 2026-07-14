//
//  ContentView.swift
//  Perkly
//

import SwiftUI

struct ContentView: View {
    @State private var selectedCategory: SpendingCategory = .groceries
    @State private var redemptionStyle: RedemptionStyle = .cash

    private var rankedCards: [CreditCard] {
        CardOptimizer.rank(for: selectedCategory, redemptionStyle: redemptionStyle, from: CardCatalogue.allCards)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Purchase") {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(SpendingCategory.allCases) { category in
                            Text(category.displayName).tag(category)
                        }
                    }
                    Picker("Redemption Style", selection: $redemptionStyle) {
                        ForEach(RedemptionStyle.allCases, id: \.self) { style in
                            Text(style.displayName).tag(style)
                        }
                    }
                }

                if let best = rankedCards.first {
                    Section("Best Card") {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(best.name)
                                .font(.headline)
                            Text("\(formattedRate(best)) per dollar spent")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section("All Cards, Ranked") {
                    ForEach(rankedCards) { card in
                        HStack {
                            Text(card.name)
                            Spacer()
                            Text(formattedRate(card))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Perkly")
        }
    }

    private func formattedRate(_ card: CreditCard) -> String {
        let cents = card.estimatedValue(for: selectedCategory, redemptionStyle: redemptionStyle)
        return String(format: "%.1f¢/$", cents)
    }
}

#Preview {
    ContentView()
}
