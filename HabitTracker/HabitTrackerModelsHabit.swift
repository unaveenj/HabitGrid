// Models/Habit.swift
// HabitGrid – Core data models
// Uses SwiftData for persistence.

import SwiftUI
import SwiftData

// MARK: - Habit Type

/// Determines how a habit's completion is measured.
enum HabitType: String, Codable, CaseIterable {
    /// Simple done / not-done toggle.
    case binary
    /// A numeric count (steps, pages, minutes, etc.).
    case numeric
}

// MARK: - Habit

/// Persisted habit definition.
@Model
final class Habit {
    @Attribute(.unique) var id: UUID
    var name: String
    /// Hex string, e.g. "#FF6B6B"
    var colorHex: String
    var targetType: String        // stored as raw String for SwiftData compatibility
    var order: Int                // display order in the grid columns
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        colorHex: String = "#4F8EF7",
        targetType: HabitType = .binary,
        order: Int = 0,
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
        self.targetType = targetType.rawValue
        self.order = order
        self.createdAt = createdAt
    }

    /// Typed accessor for targetType.
    var habitType: HabitType {
        get { HabitType(rawValue: targetType) ?? .binary }
        set { targetType = newValue.rawValue }
    }

    /// SwiftUI Color derived from the stored hex string.
    var color: Color { Color(hex: colorHex) ?? .blue }
}

// MARK: - HabitEntry

/// A single completion record for one habit on one day.
@Model
final class HabitEntry {
    @Attribute(.unique) var id: UUID
    var habitId: UUID
    /// Stored as start-of-day so date equality is straightforward.
    var date: Date
    /// For binary habits: 0 or 1. For numeric: actual count.
    var value: Int

    init(
        id: UUID = UUID(),
        habitId: UUID,
        date: Date,
        value: Int = 1
    ) {
        self.id = id
        self.habitId = habitId
        self.date = Calendar.current.startOfDay(for: date)
        self.value = value
    }
}

// MARK: - Color Hex Extension

extension Color {
    /// Creates a Color from a hex string like "#RRGGBB" or "RRGGBB".
    init?(hex: String) {
        var hex = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if hex.hasPrefix("#") { hex.removeFirst() }
        guard hex.count == 6, let value = UInt64(hex, radix: 16) else { return nil }
        let r = Double((value >> 16) & 0xFF) / 255
        let g = Double((value >> 8)  & 0xFF) / 255
        let b = Double(value & 0xFF)          / 255
        self.init(red: r, green: g, blue: b)
    }

    /// Returns a 6-character uppercase hex string for the color (best-effort; uses UIColor).
    var hexString: String {
        let ui = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(
            format: "#%02X%02X%02X",
            Int(r * 255), Int(g * 255), Int(b * 255)
        )
    }
}
