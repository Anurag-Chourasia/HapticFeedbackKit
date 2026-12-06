#if canImport(UIKit)
import UIKit

@MainActor
final class UIKitHapticBackend: HapticBackend {
    // Retained lazily so preparation and playback use the same generator.
    private lazy var selectionGenerator = UISelectionFeedbackGenerator()
    private lazy var notificationGenerator = UINotificationFeedbackGenerator()
    private var impactGenerators: [ImpactStyle: UIImpactFeedbackGenerator] = [:]

    func prepare(_ event: HapticEvent) {
        switch event {
        case .selection: selectionGenerator.prepare()
        case .impact(let style): impactGenerator(for: style).prepare()
        case .notification: notificationGenerator.prepare()
        }
    }

    func play(_ event: HapticEvent) {
        switch event {
        case .selection: selectionGenerator.selectionChanged()
        case .impact(let style): impactGenerator(for: style).impactOccurred()
        case .notification(let type): notificationGenerator.notificationOccurred(type.uiKitType)
        }
    }

    private func impactGenerator(for style: ImpactStyle) -> UIImpactFeedbackGenerator {
        if let generator = impactGenerators[style] { return generator }
        let generator = UIImpactFeedbackGenerator(style: style.uiKitStyle)
        impactGenerators[style] = generator
        return generator
    }
}

extension ImpactStyle {
    var uiKitStyle: UIImpactFeedbackGenerator.FeedbackStyle {
        switch self {
        case .light: return .light
        case .medium: return .medium
        case .heavy: return .heavy
        case .soft: return .soft
        case .rigid: return .rigid
        }
    }
}

extension NotificationType {
    var uiKitType: UINotificationFeedbackGenerator.FeedbackType {
        switch self {
        case .success: return .success
        case .warning: return .warning
        case .error: return .error
        }
    }
}
#endif
