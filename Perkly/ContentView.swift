//
//  ContentView.swift
//  Perkly
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            RecommendationView()
                .tabItem {
                    Label("Best Card", systemImage: "star.fill")
                }

            WalletView()
                .tabItem {
                    Label("My Wallet", systemImage: "wallet.pass.fill")
                }

            NavigationStack {
                Text("Settings coming soon")
                    .foregroundStyle(Color.perklyTextSecondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.perklyBackground.ignoresSafeArea())
                    .navigationTitle("Settings")
            }
            .tabItem {
                Label("Settings", systemImage: "gearshape.fill")
            }
        }
        .tint(Color.perklyAccent)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: UserWallet.self, inMemory: true)
}
