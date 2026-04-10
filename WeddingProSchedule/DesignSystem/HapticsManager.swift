import UIKit

enum HapticsManager {
    static func lightImpact() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func mediumImpact() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func softImpact() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.9)
    }

    static func rigidImpact() {
        UIImpactFeedbackGenerator(style: .rigid).impactOccurred(intensity: 0.98)
    }

    static func selection() {
        UISelectionFeedbackGenerator().selectionChanged()
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func celebration() {
        let notification = UINotificationFeedbackGenerator()
        notification.notificationOccurred(.success)

        let impact = UIImpactFeedbackGenerator(style: .rigid)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            impact.impactOccurred(intensity: 0.85)
        }
    }
}
