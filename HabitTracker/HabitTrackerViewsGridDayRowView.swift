// Views/Grid/DayRowView.swift
// HabitGrid – One row of the grid: day label + all habit cells for that day

import SwiftUI

struct DayRowView: View {

    let day:         Int
    let habits:      [Habit]
    let today:       Int         // day-of-month of today (for highlighting)
    let viewModel:   HabitGridViewModel

    // ── Sizing ───────────────────────────────────────────────────────
    private let cellSize:    CGFloat = 34
    private let cellSpacing: CGFloat = 6
    private let dayColWidth: CGFloat = 30
    private let rowHeight:   CGFloat = 38

    var isToday: Bool { day == today && isCurrentMonth }

    var isCurrentMonth: Bool {
        Calendar.current.isDate(viewModel.displayedMonth, equalTo: .now, toGranularity: .month)
    }

    var body: some View {
        HStack(spacing: cellSpacing) {
            // ── Day number label ─────────────────────────────────────
            ZStack {
                if isToday {
                    Circle()
                        .fill(Color.accentColor)
                        .frame(width: 26, height: 26)
                }
                Text("\(day)")
                    .font(.system(size: 12, weight: isToday ? .bold : .regular, design: .rounded))
                    .foregroundStyle(isToday ? .white : .secondary)
            }
            .frame(width: dayColWidth, height: rowHeight)

            // ── Cells ────────────────────────────────────────────────
            ForEach(habits) { habit in
                GridCellView(
                    habit:       habit,
                    day:         day,
                    value:       viewModel.value(for: habit, day: day),
                    onTap: { viewModel.toggleCell(habit: habit, day: day) }
                )
            }
        }
        .frame(height: rowHeight)
    }
}
