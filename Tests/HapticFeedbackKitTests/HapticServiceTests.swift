import XCTest
#if canImport(UIKit)
import UIKit
#endif
@testable import HapticFeedbackKit

@MainActor
final class HapticServiceTests: XCTestCase {
    func testSelectionRequestsOneEventWithoutImplicitPreparation() {
        let backend = RecordingBackend()
        HapticServiceImpl(backend: backend).selection()
        XCTAssertEqual(backend.played, [.selection])
        XCTAssertTrue(backend.prepared.isEmpty)
    }
    func testEveryImpactStyleRoutesThroughPublicAPI() {
        let backend = RecordingBackend()
        let service: any HapticService = HapticServiceImpl(backend: backend)
        for style in ImpactStyle.allCases { service.play(.impact(style)) }
        XCTAssertEqual(backend.played, ImpactStyle.allCases.map(HapticEvent.impact))
    }
    func testEveryNotificationTypeRoutesThroughPublicAPI() {
        let backend = RecordingBackend()
        let service: any HapticService = HapticServiceImpl(backend: backend)
        for type in NotificationType.allCases { service.play(.notification(type)) }
        XCTAssertEqual(backend.played, NotificationType.allCases.map(HapticEvent.notification))
    }
    func testPreparationDoesNotPlayFeedback() {
        let backend = RecordingBackend()
        let service = HapticServiceImpl(backend: backend)
        let events: [HapticEvent] = [.selection, .impact(.light), .notification(.success)]
        for event in events { service.prepare(event) }
        XCTAssertEqual(backend.prepared, events)
        XCTAssertTrue(backend.played.isEmpty)
    }
    func testDisabledSuppressesAllPlaybackAndPreparation() {
        let backend = RecordingBackend()
        let service = HapticServiceImpl(backend: backend)
        service.isEnabled = false
        let events = [.selection]
            + ImpactStyle.allCases.map(HapticEvent.impact)
            + NotificationType.allCases.map(HapticEvent.notification)
        for event in events {
            service.prepare(event)
            service.play(event)
        }
        XCTAssertTrue(backend.played.isEmpty)
        XCTAssertTrue(backend.prepared.isEmpty)
    }
    func testCanStartDisabledAndEnableWithoutReplayingSuppressedEvents() {
        let backend = RecordingBackend()
        let service = HapticServiceImpl(isEnabled: false, backend: backend)
        service.selection()
        service.isEnabled = true
        service.notification(.success)
        XCTAssertEqual(backend.played, [.notification(.success)])
    }
    func testRepeatedActionsAreNotSilentlyDeduplicated() {
        let backend = RecordingBackend()
        let service = HapticServiceImpl(backend: backend)
        service.selection()
        service.selection()
        XCTAssertEqual(backend.played, [.selection, .selection])
    }
    #if canImport(UIKit)
    func testUIKitImpactMappings() {
        XCTAssertEqual(ImpactStyle.light.uiKitStyle, .light)
        XCTAssertEqual(ImpactStyle.medium.uiKitStyle, .medium)
        XCTAssertEqual(ImpactStyle.heavy.uiKitStyle, .heavy)
        XCTAssertEqual(ImpactStyle.soft.uiKitStyle, .soft)
        XCTAssertEqual(ImpactStyle.rigid.uiKitStyle, .rigid)
    }
    func testUIKitNotificationMappings() {
        XCTAssertEqual(NotificationType.success.uiKitType, .success)
        XCTAssertEqual(NotificationType.warning.uiKitType, .warning)
        XCTAssertEqual(NotificationType.error.uiKitType, .error)
    }
    #endif
    func testNoOpAndDefaultBackendAcceptAllEvents() {
        // API smoke check only: Simulator cannot establish tactile quality.
        let services: [any HapticService] = [NoOpHapticService(), HapticServiceImpl()]
        let events = [.selection]
            + ImpactStyle.allCases.map(HapticEvent.impact)
            + NotificationType.allCases.map(HapticEvent.notification)
        for service in services {
            for event in events {
                service.prepare(event)
                service.play(event)
            }
        }
    }
}

@MainActor
private final class RecordingBackend: HapticBackend {
    var prepared: [HapticEvent] = []
    var played: [HapticEvent] = []
    func prepare(_ event: HapticEvent) { prepared.append(event) }
    func play(_ event: HapticEvent) { played.append(event) }
}
