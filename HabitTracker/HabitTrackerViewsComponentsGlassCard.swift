// Views/Components/GlassCard.swift
// HabitGrid – Reusable frosted-glass card modifier & shape

import SwiftUI

// MARK: - GlassCard ViewModifier

/// Wraps any view in a frosted-glass panel:
///   • ultraThinMaterial background
///   • rounded corners
///   • subtle border + drop shadow
struct GlassCard: ViewModifier {
    var cornerRadius: CGFloat    = 20
    var shadowRadius: CGFloat    = 12
    var padding: CGFloat         = 0

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .shadow(color: .black.opacity(0.12), radius: shadowRadius, x: 0, y: 4)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [.white.opacity(0.35), .white.opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
    }
}

extension View {
    /// Apply the standard HabitGrid frosted-glass card style.
    func glassCard(cornerRadius: CGFloat = 20, shadowRadius: CGFloat = 12, padding: CGFloat = 0) -> some View {
        modifier(GlassCard(cornerRadius: cornerRadius, shadowRadius: shadowRadius, padding: padding))
    }
}

// MARK: - GradientBackground

/// Full-screen animated gradient that sits behind all content.
struct GradientBackground: View {
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        LinearGradient(
            gradient: Gradient(colors: colorScheme == .dark
                ? [Color(hex: "#0F0C29")!, Color(hex: "#302B63")!, Color(hex: "#24243E")!]
                : [Color(hex: "#E8F4FD")!, Color(hex: "#D6E4F0")!, Color(hex: "#EEF2F3")!]
            ),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}
