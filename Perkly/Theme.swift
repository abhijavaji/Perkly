//
//  Theme.swift
//  Perkly
//

import SwiftUI

extension Color {
    /// Emerald green — primary accent, also the project's global tint (`AccentColor`).
    static let perklyAccent = Color("AccentColor")
    /// Soft off-white in light mode, near-black in dark mode.
    static let perklyBackground = Color("BackgroundPrimary")
    /// Card/tile surface — white in light mode, elevated dark grey in dark mode.
    static let perklyCardSurface = Color("CardSurface")
    static let perklyTextPrimary = Color("TextPrimary")
    static let perklyTextSecondary = Color("TextSecondary")
}

/// The rounded, subtly-shadowed "tile" look shared by card rows across the app.
private struct PerklyCardTile: ViewModifier {
    var cornerRadius: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .background(Color.perklyCardSurface)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 4)
    }
}

extension View {
    func perklyCardTile(cornerRadius: CGFloat = 16) -> some View {
        modifier(PerklyCardTile(cornerRadius: cornerRadius))
    }
}
