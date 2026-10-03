/// A reusable UIKit feedback service adapted from MYTV's HapticServiceImpl.
/// Hardware and system settings can suppress feedback. Keep visible confirmation too.
@MainActor
public final class HapticServiceImpl: HapticService {
    /// App-owned preference. Disabling suppresses both playback and preparation.
    public var isEnabled: Bool
    private let backend: any HapticBackend

    public init(isEnabled: Bool = true) {
        self.isEnabled = isEnabled
        self.backend = UIKitHapticBackend()
    }

    init(isEnabled: Bool = true, backend: any HapticBackend) {
        self.isEnabled = isEnabled
        self.backend = backend
    }

    public func selection() { emit(.selection) }
    public func impact(_ style: ImpactStyle) { emit(.impact(style)) }
    public func notification(_ type: NotificationType) { emit(.notification(type)) }

    public func prepare(_ event: HapticEvent) {
        guard isEnabled else { return }
        backend.prepare(event)
    }

    private func emit(_ event: HapticEvent) {
        guard isEnabled else { return }
        backend.play(event)
    }
}

@MainActor
protocol HapticBackend: AnyObject {
    func prepare(_ event: HapticEvent)
    func play(_ event: HapticEvent)
}
