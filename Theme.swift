import SwiftUI

// MARK: - App Color Palette

enum Theme {

    static var bg: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 1.0, green: 0.97, blue: 0.94),
                Color(red: 0.99, green: 0.94, blue: 0.90)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static var accent: Color {
        Color(red: 0.95, green: 0.58, blue: 0.42)
    }

    static var accentGrad: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.96, green: 0.65, blue: 0.50),
                Color(red: 0.94, green: 0.50, blue: 0.38)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var title: Color {
        Color(red: 0.2, green: 0.18, blue: 0.16)
    }

    static var sub: Color {
        Color(red: 0.45, green: 0.42, blue: 0.40)
    }

    static var body_: Color {
        Color(red: 0.3, green: 0.28, blue: 0.26)
    }

    static var card: Color {
        Color(red: 1.0, green: 0.99, blue: 0.97)
    }

    static var shadow: Color {
        Color.black.opacity(0.06)
    }
}
