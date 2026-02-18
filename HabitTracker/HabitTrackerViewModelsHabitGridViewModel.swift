// ViewModels/HabitGridViewModel.swift
// HabitGrid – Central ViewModel
//
// Owns all business logic: month navigation, grid state,
// streak / completion stats, and CSV generation.

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

// MARK: - HabitGridViewModel

@MainActor
@Observable
final class HabitGridViewModel {

    // ── Injected context ────────────────────────────────────────────
    var modelContext: ModelContext

    // ── State ───────────────────────────────────────────────────────
    var habits:  [Habit]       = []
    var entries: [HabitEntry]  = []

    /// The month currently displayed.
    var displayedMonth: Date = Calendar.current.startOfMonth(for: .now)

    /// Controls export sheet.
    var isExporting: Bool  = false
    var csvDocument: CSVDocument?

    /// Controls Add-Habit sheet.
    var isAddingHabit: Bool = false

    /// Currently selected habit for editing (nil = create new).
    var editingHabit: Habit? = nil

    /// Numeric entry popover state.
    var numericEntryTarget: (habit: Habit, date: Date)? = nil
    var numericEntryText: String = ""

    // ── Computed helpers ────────────────────────────────────────────

    /// All day numbers in the displayed month (1…28/29/30/31).
    var daysInMonth: [Int] {
        let cal   = Calendar.current
        let range = cal.range(of: .day, in: .month, for: displayedMonth)!
        return Array(range)
    }

    /// Human-readable "Month YYYY" string.
    var monthTitle: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "MMMM yyyy"
        return fmt.string(from: displayedMonth)
    }

    /// Habits sorted by their stored order index.
    var sortedHabits: [Habit] { habits.sorted { $0.order < $1.order } }

    // ── Init ────────────────────────────────────────────────────────

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        fetchAll()
    }

    // MARK: - Fetching

    func fetchAll() {
        fetchHabits()
        fetchEntries()
    }

    func fetchHabits() {
        let descriptor = FetchDescriptor<Habit>(sortBy: [SortDescriptor(\.order)])
        habits = (try? modelContext.fetch(descriptor)) ?? []
    }

    func fetchEntries() {
        // Fetch only entries for the displayed month for performance.
        let cal   = Calendar.current
        let start = displayedMonth
        guard let end = cal.date(byAdding: .month, value: 1, to: start) else { return }
        let pred  = #Predicate<HabitEntry> { $0.date >= start && $0.date < end }
        let descriptor = FetchDescriptor<HabitEntry>(predicate: pred)
        entries = (try? modelContext.fetch(descriptor)) ?? []
    }

    // MARK: - Month Navigation

    func previousMonth() {
        displayedMonth = Calendar.current.date(byAdding: .month, value: -1, to: displayedMonth)!
        fetchEntries()
    }

    func nextMonth() {
        displayedMonth = Calendar.current.date(byAdding: .month, value: 1, to: displayedMonth)!
        fetchEntries()
    }

    // MARK: - Entry Lookup

    /// Returns the entry (if any) for a habit on a given day number in the displayed month.
    func entry(for habit: Habit, day: Int) -> HabitEntry? {
        guard let date = date(for: day) else { return nil }
        return entries.first { $0.habitId == habit.id && $0.date == date }
    }

    /// Completion value (0 if no entry).
    func value(for habit: Habit, day: Int) -> Int {
        entry(for: habit, day: day)?.value ?? 0
    }

    /// Whether a cell is considered "completed" (value > 0).
    func isCompleted(for habit: Habit, day: Int) -> Bool {
        value(for: habit, day: day) > 0
    }

    // MARK: - Toggle / Set

    /// Toggles a binary habit cell or opens the numeric popover.
    /// Returns `true` if the action was a completion (new entry created).
    @discardableResult
    func toggleCell(habit: Habit, day: Int) -> Bool {
        guard let date = date(for: day) else { return false }

        if habit.habitType == .numeric {
            // Open numeric popover instead of toggling.
            numericEntryTarget = (habit, date)
            numericEntryText   = entry(for: habit, day: day).map { "\($0.value)" } ?? ""
            return false
        }

        // Binary toggle
        if let existing = entry(for: habit, day: day) {
            modelContext.delete(existing)
            entries.removeAll { $0.id == existing.id }
            save()
            return false
        } else {
            let newEntry = HabitEntry(habitId: habit.id, date: date, value: 1)
            modelContext.insert(newEntry)
            entries.append(newEntry)
            save()
            return true
        }
    }

    /// Commits a numeric value from the popover.
    func commitNumericEntry() {
        guard
            let target = numericEntryTarget,
            let intVal = Int(numericEntryText)
        else {
            numericEntryTarget = nil
            return
        }

        if let existing = entries.first(where: { $0.habitId == target.habit.id && $0.date == target.date }) {
            if intVal <= 0 {
                modelContext.delete(existing)
                entries.removeAll { $0.id == existing.id }
            } else {
                existing.value = intVal
            }
        } else if intVal > 0 {
            let newEntry = HabitEntry(habitId: target.habit.id, date: target.date, value: intVal)
            modelContext.insert(newEntry)
            entries.append(newEntry)
        }

        numericEntryTarget = nil
        numericEntryText   = ""
        save()
    }

    // MARK: - Habit CRUD

    /// Adds a new habit at the end of the list.
    func addHabit(name: String, colorHex: String, type: HabitType) {
        let order  = (habits.map(\.order).max() ?? -1) + 1
        let habit  = Habit(name: name, colorHex: colorHex, targetType: type, order: order)
        modelContext.insert(habit)
        habits.append(habit)
        save()
    }

    /// Updates an existing habit's metadata.
    func updateHabit(_ habit: Habit, name: String, colorHex: String, type: HabitType) {
        habit.name      = name
        habit.colorHex  = colorHex
        habit.habitType = type
        save()
    }

    /// Removes a habit and all of its entries.
    func deleteHabit(_ habit: Habit) {
        // Delete all entries for this habit
        let orphans = entries.filter { $0.habitId == habit.id }
        orphans.forEach { modelContext.delete($0) }
        entries.removeAll { $0.habitId == habit.id }
        // Delete habit itself
        modelContext.delete(habit)
        habits.removeAll { $0.id == habit.id }
        save()
    }

    func deleteHabits(at offsets: IndexSet) {
        let targets = offsets.map { sortedHabits[$0] }
        targets.forEach { deleteHabit($0) }
    }

    // MARK: - Statistics

    /// Completion percentage for a habit in the displayed month (days up to today).
    func completionRate(for habit: Habit) -> Double {
        let cal          = Calendar.current
        let today        = Date.now
        let isThisMonth  = cal.isDate(displayedMonth, equalTo: today, toGranularity: .month)
        let dayLimit     = isThisMonth ? cal.component(.day, from: today) : daysInMonth.count

        guard dayLimit > 0 else { return 0 }
        let completedCount = daysInMonth.prefix(dayLimit).filter { isCompleted(for: habit, day: $0) }.count
        return Double(completedCount) / Double(dayLimit)
    }

    /// Current streak (consecutive completed days ending today) for a habit.
    func streak(for habit: Habit) -> Int {
        let cal     = Calendar.current
        var current = cal.startOfDay(for: Date.now)
        var streak  = 0

        while true {
            let day = cal.component(.day, from: current)
            // Check only within displayed month
            guard cal.isDate(current, equalTo: displayedMonth, toGranularity: .month) else { break }
            guard isCompleted(for: habit, day: day) else { break }
            streak  += 1
            current  = cal.date(byAdding: .day, value: -1, to: current)!
        }
        return streak
    }

    // MARK: - CSV Export

    func prepareCSVExport() {
        let cal = Calendar.current
        var lines = ["Date,Habit Name,Value"]

        for day in daysInMonth {
            guard let date = date(for: day) else { continue }
            let dateStr = ISO8601DateFormatter().string(from: date).prefix(10)
            for habit in sortedHabits {
                let val = value(for: habit, day: day)
                lines.append("\(dateStr),\(habit.name),\(val)")
            }
        }

        let csv = lines.joined(separator: "\n")
        csvDocument = CSVDocument(csvString: csv, filename: "HabitGrid-\(monthTitle).csv")
        isExporting = true
        _ = cal  // suppress warning
    }

    // MARK: - Private helpers

    private func date(for day: Int) -> Date? {
        var comps       = Calendar.current.dateComponents([.year, .month], from: displayedMonth)
        comps.day       = day
        guard let date  = Calendar.current.date(from: comps) else { return nil }
        return Calendar.current.startOfDay(for: date)
    }

    private func save() {
        try? modelContext.save()
    }
}

// MARK: - Calendar Extension

extension Calendar {
    /// Returns the first day of the month containing `date`.
    func startOfMonth(for date: Date) -> Date {
        let comps = dateComponents([.year, .month], from: date)
        return self.date(from: comps) ?? date
    }
}
