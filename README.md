# HapticFeedbackKit

A small open-source iOS library for selection, impact and notification feedback. Extracted and adapted from [Anurag Chourasia’s MYTV app](https://github.com/Anurag-Chourasia/myTV).

**iOS 15+ · Swift tools 5.9+ · UIKit · MIT · No external dependencies**

## Install

In Xcode choose **File → Add Package Dependencies** and enter:

```text
https://github.com/Anurag-Chourasia/HapticFeedbackKit.git
```

Choose **Up to Next Major Version** from **1.0.0**, then add the `HapticFeedbackKit` library product to your iOS app target. Use **Exact Version: 1.0.0** for a shared classroom baseline and commit the app’s `Package.resolved`.

For a consuming Swift package:

```swift
.package(url: "https://github.com/Anurag-Chourasia/HapticFeedbackKit.git", from: "1.0.0")
// In the iOS target's dependencies:
.product(name: "HapticFeedbackKit", package: "HapticFeedbackKit")
```

This is a source Swift package, not a prebuilt binary XCFramework. It requires UIKit on iOS; macOS, watchOS, tvOS and Linux are not supported platforms.

## Use from SwiftUI

Retain the service at a stable owner. This example uses `@State` to keep the reference for the view’s lifetime; the service does not publish presentation state.

```swift
import SwiftUI
import HapticFeedbackKit

@MainActor
struct FeedbackDemo: View {
    @State private var haptics = HapticServiceImpl()
    @State private var feedbackEnabled = true

    var body: some View {
        Form {
            Toggle("Haptic feedback", isOn: $feedbackEnabled)
                .onChange(of: feedbackEnabled) { haptics.isEnabled = $0 }
            Button("Selection changed") { haptics.selection() }
            Button("Light impact") { haptics.impact(.light) }
            Button("Success") { haptics.notification(.success) }
        }
    }
}
```

This is a demonstration screen. In a product, connect feedback to a meaningful event and keep visible confirmation. For an asynchronous save, request success feedback **after** the save succeeds; request error feedback alongside the visible error on failure. The API returns no hardware-delivery acknowledgement.

## Use from UIKit or another main-actor owner

```swift
import UIKit
import HapticFeedbackKit

@MainActor
final class ChoiceViewController: UIViewController {
    private let haptics: any HapticService

    init(haptics: any HapticService) {
        self.haptics = haptics
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError("Use init(haptics:)") }

    func selectionDidChange() {
        haptics.selection()
    }
}
// Create with HapticServiceImpl(), NoOpHapticService(), or a test recorder.
```

## Public API

| API | Behaviour |
| --- | --- |
| `HapticService` | Main-actor protocol for selection, impact, notification and advance preparation |
| `HapticServiceImpl(isEnabled:)` | UIKit implementation; enabled by default |
| `isEnabled` | App-owned switch; suppresses playback and preparation when false |
| `selection()` | Selection feedback |
| `impact(_:)` | Light, medium, heavy, soft or rigid |
| `notification(_:)` | Success, warning or error |
| `play(_ event:)` | Protocol extension accepting an equatable, sendable `HapticEvent` |
| `prepare(_ event:)` | Optional advance preparation of the same retained generator |
| `NoOpHapticService` | Intentional silence for previews and workflows without haptics |

Generators are retained lazily. Preparation and playback use the same instance; there is no timer, continuous engine or background task. `prepare` is useful shortly **before** a predictable event, such as during an interaction. Calling it immediately before playback does not reduce latency. The service does not prepare automatically on every tap. [Apple’s preparation guidance](https://developer.apple.com/documentation/uikit/uifeedbackgenerator/prepare()).

Calls are main-actor isolated. From asynchronous work, return to your main-actor UI owner before requesting feedback. Repeated calls represent repeated events; the package does not throttle or deduplicate them. Apply restraint at the product boundary.

## Preferences, accessibility and hardware

The package does not infer a haptic preference from Reduce Motion. That accessibility setting describes motion, while this library exposes an explicit `isEnabled` control for the host app’s feedback preference. Apps that intentionally couple those preferences can implement that policy themselves. The library does not bypass hardware availability or system policy. [Apple’s Reduce Motion property](https://developer.apple.com/documentation/uikit/uiaccessibility/isreducemotionenabled).

Haptics supplement text, visual state and accessible controls. They cannot be the only indication of a saved note or a failure. A call can succeed without a felt response on unsupported hardware or when system settings suppress feedback. Use a compatible physical iPhone to evaluate strength, timing, repetition and disabled behaviour. A simulator or recording fake verifies requests, not tactile output. [Apple’s feedback generator overview](https://developer.apple.com/documentation/uikit/uifeedbackgenerator).

There is no analytics, network access, persistence or app resource dependency. Store the user’s feedback preference in the host app if needed.

## Test

Use Xcode and an installed iPhone simulator. Plain `swift test` on macOS cannot compile this UIKit package.

```sh
xcrun simctl list devices available
xcodebuild -scheme HapticFeedbackKit \
  -destination 'platform=iOS Simulator,id=YOUR-SIMULATOR-UUID' \
  -derivedDataPath /tmp/HapticFeedbackKit \
  CODE_SIGNING_ALLOWED=NO \
  SWIFT_STRICT_CONCURRENCY=complete SWIFT_TREAT_WARNINGS_AS_ERRORS=YES test
```

Ten tests cover event routing, preparation without playback, disabled suppression, re-enabling without replay, repeated events and UIKit mappings. A simulator smoke test also calls the default adapter and no-op implementation. An injected internal backend records requests; it cannot measure vibration. GitHub Actions selects an available iPhone simulator and runs these checks.

Initial verification: Xcode 27.0, iOS 27.0 Simulator. The declared iOS 15 deployment floor is not a claim that every OS/device combination has been physically tested.

## Origin and migration from MYTV

The protocol/implementation split and three feedback categories come from MYTV’s `HapticService.swift` and `HapticServiceImpl.swift`, authored by Anurag Chourasia. The extraction makes the contract public and main-actor isolated, retains generators, adds soft/rigid impact styles, explicit preparation, an enable switch, a no-op service and tests.

MYTV previously created a fresh generator and prepared immediately before playback, and suppressed feedback when Reduce Motion was enabled. The new API separates preparation from playback and makes suppression an explicit host preference. Existing custom protocol conformers must add `prepare(_:)` and obey main-actor isolation. The original MYTV repository is not modified or relicensed by this extraction.

Released under the [MIT License](LICENSE), copyright Anurag Chourasia. Include relevant tests and device-verification limits with contributions.
