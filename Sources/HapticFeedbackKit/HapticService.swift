/// Portable descriptions of UIKit feedback; no device output is guaranteed.
public enum ImpactStyle: CaseIterable, Hashable, Sendable {
    case light, medium, heavy, soft, rigid
}

public enum NotificationType: CaseIterable, Hashable, Sendable {
    case success, warning, error
}

public enum HapticEvent: Equatable, Sendable {
    case selection
    case impact(ImpactStyle)
    case notification(NotificationType)
}

/// Call and retain your feedback service on the main actor.
@MainActor
public protocol HapticService: AnyObject {
    func selection()
    func impact(_ style: ImpactStyle)
    func notification(_ type: NotificationType)
    /// Optional advance preparation; calling immediately before playback adds no latency benefit.
    func prepare(_ event: HapticEvent)
}

public extension HapticService {
    func play(_ event: HapticEvent) {
        switch event {
        case .selection: selection()
        case .impact(let style): impact(style)
        case .notification(let type): notification(type)
        }
    }
}

/// Use when feedback is intentionally absent, such as previews and non-haptic flows.
@MainActor
public final class NoOpHapticService: HapticService {
    public init() {}
    public func selection() {}
    public func impact(_ style: ImpactStyle) {}
    public func notification(_ type: NotificationType) {}
    public func prepare(_ event: HapticEvent) {}
}
