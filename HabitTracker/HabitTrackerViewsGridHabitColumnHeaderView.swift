// Views/Grid/HabitColumnHeaderView.swift
// HabitGrid – Column header showing habit name + color chip

import SwiftUI

struct HabitColumnHeaderView: View {

    let habit:        Habit
    let streak:       Int
    let completion:   Double      // 0…1
    let onDelete:     () -> Void
    let onEdit:       () -> Void

    @State private var showMenu = false

    private let colWidth: CGFloat = 34

    var body: some View {
        VStack(spacing: 4) {
            // ── Color chip ───────────────────────────────────────────
            Circle()
                .fill(habit.color)
                .frame(width: 14, height: 14)
                .shadow(color: habit.color.opacity(0.6), radius: 4, x: 0, y: 2)

            // ── Habit name (rotated 90°) ─────────────────────────────
            Text(habit.name)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .fixedSize()
                .rotationEffect(.degrees(-55))
                .frame(width: colWidth, height: 56)

            // ── Completion ring with percentage ─────────────────────
            ZStack {
                Circle()
                    .stroke(Color.primary.opacity(0.1), lineWidth: 3)
                Circle()
                    .trim(from: 0, to: completion)
                    .stroke(habit.color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .rotationEffect(.degrees(-90))

                Text("\(Int(completion * 100))%")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundStyle(completion > 0 ? habit.color : .secondary)
                    .minimumScaleFactor(0.6)
            }
            .frame(width: 32, height: 32)
            .animation(.easeInOut(duration: 0.4), value: completion)
        }
        .frame(width: colWidth)
        .contentShape(Rectangle())
        .onLongPressGesture(minimumDuration: 0.4) {
            HapticHelper.impact(.medium)
            showMenu = true
        }
        .confirmationDialog(habit.name, isPresented: $showMenu) {
            Button("Edit habit") { onEdit() }
            Button("Delete habit", role: .destructive) { onDelete() }
        }
    }
}
