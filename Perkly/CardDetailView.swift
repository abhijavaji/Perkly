//
//  CardDetailView.swift
//  Perkly
//

import SwiftUI

struct CardDetailView: View {
    let card: CreditCard

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                hero
                earnRatesSection

                if card.rewardsCurrency != .cashBack {
                    pointValueSection
                }

                if !card.benefits.isEmpty {
                    benefitsSection
                }
            }
            .padding()
        }
        .background(Color.perklyBackground.ignoresSafeArea())
        .navigationTitle(card.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Hero

    private var hero: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(card.network.rawValue.uppercased())
                .font(.caption)
                .fontWeight(.bold)
                .tracking(1)
                .foregroundStyle(.white.opacity(0.85))

            Spacer()

            VStack(alignment: .leading, spacing: 4) {
                Text(card.name)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                Text(card.issuer)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
            }

            Spacer().frame(height: 10)

            Text(formattedAnnualFee)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.85))
        }
        .padding(20)
        .frame(maxWidth: .infinity, minHeight: 190, alignment: .topLeading)
        .background(
            LinearGradient(
                colors: [Color.perklyAccent, Color.perklyAccent.opacity(0.6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: Color.perklyAccent.opacity(0.35), radius: 16, x: 0, y: 8)
    }

    // MARK: - Earn rates

    private var earnRatesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Earn Rates")
                .font(.headline)
                .foregroundStyle(Color.perklyTextPrimary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(SpendingCategory.allCases) { category in
                    earnRateTile(category)
                }
            }
        }
    }

    private func earnRateTile(_ category: SpendingCategory) -> some View {
        let rate = card.earnRates.rate(for: category)
        let isBest = isBestCategory(category)

        return VStack(alignment: .leading, spacing: 8) {
            Text(category.displayName)
                .font(.caption)
                .foregroundStyle(Color.perklyTextSecondary)
                .lineLimit(1)

            Text(formattedEarnRate(rate))
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(Color.perklyTextPrimary)

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.perklyAccent.opacity(0.15))
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.perklyAccent)
                        .frame(width: geometry.size.width * min(rate / max(bestEarnRate, 0.0001), 1.0))
                }
            }
            .frame(height: 6)

            if isBest {
                Text("Best for you")
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Color.perklyAccent))
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .perklyCardTile(cornerRadius: 14)
    }

    // MARK: - Point value

    private var pointValueSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Point Value")
                .font(.headline)
                .foregroundStyle(Color.perklyTextPrimary)

            VStack(spacing: 0) {
                infoRow("Rewards Currency", card.rewardsCurrency.rawValue)
                Divider().padding(.leading, 16)
                infoRow("Cash/Statement Credit Value", formattedCPP(card.pointValuation.cashCPP))
                Divider().padding(.leading, 16)
                infoRow("Best-Case Redemption Value", formattedCPP(card.pointValuation.pointsCPP))
            }
            .perklyCardTile()
        }
    }

    // MARK: - Benefits

    private var benefitsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Benefits")
                .font(.headline)
                .foregroundStyle(Color.perklyTextPrimary)

            VStack(spacing: 0) {
                ForEach(Array(card.benefits.enumerated()), id: \.element.id) { index, benefit in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(benefit.name)
                            .foregroundStyle(Color.perklyTextPrimary)
                        if let details = benefit.details {
                            Text(details)
                                .font(.subheadline)
                                .foregroundStyle(Color.perklyTextSecondary)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    if index < card.benefits.count - 1 {
                        Divider().padding(.leading, 16)
                    }
                }
            }
            .perklyCardTile()
        }
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        LabeledContent(label) {
            Text(value)
                .foregroundStyle(Color.perklyTextSecondary)
        }
        .padding(16)
    }

    private var bestEarnRate: Double {
        SpendingCategory.allCases.map { card.earnRates.rate(for: $0) }.max() ?? 0
    }

    private func isBestCategory(_ category: SpendingCategory) -> Bool {
        card.earnRates.rate(for: category) == bestEarnRate
    }

    private var formattedAnnualFee: String {
        card.annualFee == 0 ? "No annual fee" : "\(card.annualFee.formatted(.currency(code: "CAD"))) / year"
    }

    private func formattedEarnRate(_ rate: Double) -> String {
        card.rewardsCurrency == .cashBack
            ? String(format: "%.1f¢ per dollar", rate)
            : String(format: "%.1f pts per dollar", rate)
    }

    private func formattedCPP(_ cpp: Double) -> String {
        String(format: "%.1f¢ per point", cpp)
    }
}

#Preview {
    NavigationStack {
        CardDetailView(card: .amexCobalt)
    }
}
