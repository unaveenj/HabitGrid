// Models/SampleData.swift
// HabitGrid – Preview / development sample data

import SwiftUI
import SwiftData

/// Provides an in-memory SwiftData container seeded with sample habits and entries
/// so all previews look populated from day one.
@MainActor
enum SampleData {

    // MARK: - Palette

    static let palette: [String] = [
        "#FF6B6B", "#FF9F43", "#FECA57", "#48DBFB",
        "#1DD1A1", "#4F8EF7", "#A29BFE", "#FD79A8",
        "#6C5CE7", "#00B894"
    ]

    // MARK: - Container

    /// A fully in-memory container used by SwiftUI previews.
    static var previewContainer: ModelContainer = {
        let schema = Schema([Habit.self, HabitEntry.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: schema, configurations: config)

        // ── Seed habits ──────────────────────────────────────────────
        let habits: [(String, String, HabitType)] = [
            ("Study 3h",    "#4F8EF7", .binary),
            ("10K Steps",   "#1DD1A1", .numeric),
            ("Meditate",    "#A29BFE", .binary),
            ("Read 30m",    "#FF6B6B", .binary),
            ("No Sugar",    "#FECA57", .binary),
        ]

        var savedHabits: [Habit] = []
        for (idx, (name, hex, type)) in habits.enumerated() {
            let habit = Habit(name: name, colorHex: hex, targetType: type, order: idx)
            container.mainContext.insert(habit)
            savedHabits.append(habit)
        }

        // ── Seed entries for current month ───────────────────────────
        let calendar = Calendar.current
        let today    = Date.now
        let comps    = calendar.dateComponents([.year, .month], from: today)
        let start    = calendar.date(from: comps)!
        let dayCount = calendar.range(of: .day, in: .month, for: today)!.count

        for dayOffset in 0..<min(dayCount, calendar.component(.day, from: today)) {
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: start) else { continue }
            for habit in savedHabits {
                // Randomly fill ~70 % of cells so the grid looks realistic
                guard Int.random(in: 0..<10) < 7 else { continue }
                let val = habit.habitType == .numeric ? Int.random(in: 1000...15000) : 1
                let entry = HabitEntry(habitId: habit.id, date: day, value: val)
                container.mainContext.insert(entry)
            }
        }

        return container
    }()
}
