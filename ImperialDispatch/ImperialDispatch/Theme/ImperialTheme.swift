import SwiftUI

/// Imperial design system - dark, commanding, and precise.
enum ImperialTheme {
    // MARK: - Colors
    
    /// Near-black background, like the void of space
    static let background = Color(red: 0.04, green: 0.05, blue: 0.07)
    
    /// Slightly lighter panel color for cards
    static let panel = Color(red: 0.09, green: 0.10, blue: 0.13)
    
    /// Elevated panel for nested elements
    static let panelElevated = Color(red: 0.13, green: 0.15, blue: 0.19)
    
    /// Imperial crimson - the color of command
    static let crimson = Color(red: 0.85, green: 0.15, blue: 0.11)
    
    /// Brighter red for active/alert states
    static let alertRed = Color(red: 1.0, green: 0.23, blue: 0.19)
    
    /// Imperial steel - cold metallic gray-blue
    static let steel = Color(red: 0.55, green: 0.62, blue: 0.70)
    
    /// Primary text - stark white
    static let textPrimary = Color.white
    
    /// Secondary text - muted steel
    static let textSecondary = Color(red: 0.55, green: 0.60, blue: 0.66)
    
    /// Success/confirmed - hologram green
    static let holoGreen = Color(red: 0.30, green: 0.85, blue: 0.45)
    
    /// Warning - imperial gold
    static let gold = Color(red: 0.90, green: 0.72, blue: 0.25)
    
    /// Border color for panels
    static let border = Color(red: 0.20, green: 0.23, blue: 0.28)
    
    // MARK: - Gradients
    
    static let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 0.05, green: 0.06, blue: 0.09),
            Color(red: 0.02, green: 0.03, blue: 0.04)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let crimsonGradient = LinearGradient(
        colors: [
            Color(red: 0.85, green: 0.15, blue: 0.11),
            Color(red: 0.60, green: 0.08, blue: 0.06)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let panelGradient = LinearGradient(
        colors: [
            Color(red: 0.11, green: 0.12, blue: 0.16),
            Color(red: 0.07, green: 0.08, blue: 0.11)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - View Modifiers

struct ImperialPanel: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(ImperialTheme.panelGradient)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(ImperialTheme.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct ImperialHeaderText: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(.caption, design: .monospaced, weight: .bold))
            .tracking(2)
            .foregroundColor(ImperialTheme.textSecondary)
            .textCase(.uppercase)
    }
}

extension View {
    func imperialPanel() -> some View {
        modifier(ImperialPanel())
    }
    
    func imperialHeader() -> some View {
        modifier(ImperialHeaderText())
    }
}
