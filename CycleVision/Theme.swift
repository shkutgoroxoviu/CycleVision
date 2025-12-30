import SwiftUI

struct AppTheme {
    // MARK: - Primary Colors (Orange & Yellow palette)
    static let primaryOrange = Color(red: 1.0, green: 0.45, blue: 0.0)
    static let brightOrange = Color(red: 1.0, green: 0.55, blue: 0.15)
    static let deepOrange = Color(red: 0.9, green: 0.35, blue: 0.0)
    static let primaryYellow = Color(red: 1.0, green: 0.78, blue: 0.0)
    static let goldenYellow = Color(red: 1.0, green: 0.68, blue: 0.0)
    static let lightYellow = Color(red: 1.0, green: 0.92, blue: 0.65)
    
    // MARK: - Background Colors
    static let backgroundPrimary = Color(red: 0.98, green: 0.96, blue: 0.93)
    static let backgroundSecondary = Color(red: 1.0, green: 0.98, blue: 0.95)
    static let cardBackground = Color.white
    
    // MARK: - Text Colors
    static let textPrimary = Color(red: 0.15, green: 0.12, blue: 0.1)
    static let textSecondary = Color(red: 0.45, green: 0.4, blue: 0.35)
    static let textOnOrange = Color.white
    
    // MARK: - Accent Colors
    static let accentGreen = Color(red: 0.3, green: 0.75, blue: 0.45)
    static let accentRed = Color(red: 0.95, green: 0.35, blue: 0.3)
    
    // MARK: - Gradients
    static let primaryGradient = LinearGradient(
        colors: [primaryOrange, goldenYellow],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let sunriseGradient = LinearGradient(
        colors: [deepOrange, primaryOrange, primaryYellow],
        startPoint: .bottomLeading,
        endPoint: .topTrailing
    )
    
    static let warmGradient = LinearGradient(
        colors: [lightYellow, primaryYellow, brightOrange],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let cardGradient = LinearGradient(
        colors: [Color.white, Color(red: 1.0, green: 0.99, blue: 0.97)],
        startPoint: .top,
        endPoint: .bottom
    )
}

// MARK: - Custom View Modifiers

struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(AppTheme.cardBackground)
            .cornerRadius(16)
            .shadow(color: AppTheme.deepOrange.opacity(0.08), radius: 8, x: 0, y: 4)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(AppTheme.primaryGradient)
            .cornerRadius(14)
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .medium))
            .foregroundColor(AppTheme.primaryOrange)
            .padding(.vertical, 12)
            .padding(.horizontal, 20)
            .background(AppTheme.primaryOrange.opacity(0.12))
            .cornerRadius(10)
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardStyle())
    }
}

