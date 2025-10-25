//
//  ColorTheme.swift
//  S2017
//
//  Created by IGOR on 16/10/2025.
//

import SwiftUI

extension Color {
    // Lava Theme Colors
    static let primaryBackground = Color(red: 0.051, green: 0.047, blue: 0.114) // #0D0C1D
    static let accentLava = Color(red: 1.0, green: 0.231, blue: 0.114) // #FF3B1D
    static let moltenGold = Color(red: 1.0, green: 0.620, blue: 0.0) // #FF9E00
    static let textPrimary = Color(red: 0.961, green: 0.961, blue: 0.961) // #F5F5F5
    
    // Gradient combinations
    static let lavaGradient = LinearGradient(
        colors: [Color.primaryBackground, Color.accentLava.opacity(0.3)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let moltenGradient = LinearGradient(
        colors: [Color.accentLava, Color.moltenGold],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    static let backgroundGradient = LinearGradient(
        colors: [Color.primaryBackground, Color.primaryBackground.opacity(0.8), Color.accentLava.opacity(0.1)],
        startPoint: .top,
        endPoint: .bottom
    )
}
