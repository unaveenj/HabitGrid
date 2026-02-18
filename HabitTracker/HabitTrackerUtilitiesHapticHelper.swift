// Utilities/HapticHelper.swift
// HabitGrid – Lightweight haptic feedback wrapper

import UIKit
import AudioToolbox

/// Centralises haptic feedback so every call site stays clean.
enum HapticHelper {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        let gen = UIImpactFeedbackGenerator(style: style)
        gen.impactOccurred()
    }

    static func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(type)
    }

    static func selection() {
        let gen = UISelectionFeedbackGenerator()
        gen.selectionChanged()
    }

    /// Success haptic + subtle "tink" sound for habit completion.
    static func completionFeedback() {
        notification(.success)
        AudioServicesPlaySystemSound(1057)
    }
}
