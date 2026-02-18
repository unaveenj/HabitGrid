// Views/Grid/GridCellView.swift
// HabitGrid – A single day × habit cell in the grid

import SwiftUI

// MARK: - GridCellView

struct GridCellView: View {

    let habit:       Habit
    let day:         Int
    let value:       Int          // 0 = incomplete

    /// Called on tap (binary toggle or open numeric popover).
    /// Returns `true` if the action was a completion.
    let onTap: () -> Bool

    // Animation state
    @State private var isPressed = false

    // ── Sizing ───────────────────────────────────────────────────────
    private let cellSize: CGFloat = 34

    var body: some View {
        RoundedRectangle(cornerRadius: 8, style: .continuous)
            .fill(cellColor)
            .frame(width: cellSize, height: cellSize)
            .overlay(numericLabel)
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.15), lineWidth: 0.5)
            )
            .scaleEffect(isPressed ? 0.82 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: isPressed)
            .animation(.easeInOut(duration: 0.2), value: value)
            .onTapGesture {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
                    isPressed = true
                }
                let wasCompletion = onTap()
                if wasCompletion {
                    HapticHelper.completionFeedback()
                } else {
                    HapticHelper.impact(.light)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                    withAnimation { isPressed = false }
                }
            }
    }

    // MARK: - Helpers

    @ViewBuilder
    private var numericLabel: some View {
        if habit.habitType == .numeric && value > 0 {
            Text(shortLabel(for: value))
                .font(.system(size: 8, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.horizontal, 2)
        }
    }

    private var cellColor: Color {
        guard value > 0 else {
            return Color.primary.opacity(0.06)
        }
        return habit.color
    }

    private func shortLabel(for val: Int) -> String {
        if val >= 1_000 {
            let thousands = Double(val) / 1000.0
            if thousands == thousands.rounded(.down) {
                return "\(Int(thousands))k"
            }
            return String(format: "%.1fk", thousands)
        }
        return "\(val)"
    }
}

// MARK: - Preview

#Preview {
    let habit = Habit(name: "Steps", colorHex: "#1DD1A1", targetType: .numeric)
    return HStack(spacing: 6) {
        GridCellView(habit: habit, day: 1, value: 0,     onTap: { false })
        GridCellView(habit: habit, day: 2, value: 1,     onTap: { false })
        GridCellView(habit: habit, day: 3, value: 8500,  onTap: { false })
        GridCellView(habit: habit, day: 4, value: 15000, onTap: { false })
    }
    .padding()
    .background(GradientBackground())
}
