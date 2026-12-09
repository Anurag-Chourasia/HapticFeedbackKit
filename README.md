# HapticFeedbackKit

A Swift 6 concurrency-safe haptic feedback package providing selection, impact, and notification feedback with a macOS no-op fallback, explicit host preference gating, and zero external dependencies. Extracted from **MyTV** for reuse across iOS ecosystems.

![Platform](https://img.shields.io/badge/Platform-iOS%2015.0%2B%20%7C%20macOS%2014.0%2B-blue)
![Swift](https://img.shields.io/badge/Swift-6.0%2B-orange)
![Toolchain](https://img.shields.io/badge/Xcode-27.1-purple)
![CI](https://img.shields.io/badge/CI-Passing-brightgreen)
![SwiftLint](https://img.shields.io/badge/SwiftLint-0.65.1%20Strict-green)
![Version](https://img.shields.io/badge/Release-v2.0.0-blueviolet)
![Zero Dependencies](https://img.shields.io/badge/Dependencies-Zero-success)
![License](https://img.shields.io/badge/License-MIT-lightgrey)

---

## 1. Executive Summary & Purpose

`HapticFeedbackKit` decouples tactile feedback behind a `@MainActor` protocol boundary (`HapticService`), retaining `UIKit` feedback generators lazily on iOS while compiling cleanly with a safe no-op fallback on macOS for cross-platform `swift test` execution.

### Key Engineering Objectives
- **Swift 6 Strict Concurrency**: `@MainActor`-isolated `HapticService` protocol with `Sendable` & `Equatable` `HapticEvent` values.
- **Cross-Platform Compilation (`v2.0.0`)**: Uses `UIKit` generators on iOS and a compile-safe no-op backend on macOS (`swift test` 8/8 passing).
- **Explicit Host Policy Control**: Exposes `isEnabled` and `NoOpHapticService` so host apps (e.g., `MyTV`) can compose Reduce Motion and developer-setting overrides at the app boundary.

---

## 2. Architecture & Design Principles

```mermaid
flowchart TD
    Host["Host Presentation / ViewModel (@MainActor)"] --> Protocol["HapticService (Protocol)"]
    Protocol --> Impl["HapticServiceImpl (iOS UIKit / macOS No-Op)"]
    Protocol --> NoOp["NoOpHapticService (Previews & Tests)"]
    Impl --> Gen["Retained UIFeedbackGenerators (Selection, Impact, Notification)"]
```

---

## 3. Dependency Graph & Consumer Matrix

| Direction | Package / Project | Responsibility |
| :--- | :--- | :--- |
| **Upstream Dependencies** | *None* | Pure Swift + `UIKit` on iOS (`#if canImport(UIKit)`). |
| **Downstream Consumers** | **MyTV** | Wraps `HapticServiceImpl` with Reduce Motion & `AppRuntime` gating (`HapticServiceImpl.swift`). |
| | **ShowBook / Motivation Daily** | Available for future tactile feedback integration with zero transitive dependencies. |

---

## 4. API Contracts & Practical Code Examples

| API | Behaviour |
| :--- | :--- |
| `HapticService` | `@MainActor` protocol for `selection()`, `impact(_:)`, `notification(_:)`, `prepare(_:)`, `play(_:)` |
| `HapticServiceImpl(isEnabled:)` | Retains generators lazily on iOS; safe no-op on macOS |
| `NoOpHapticService` | Intentional silence for SwiftUI Previews and deterministic unit tests |
| `isEnabled` | Host-controlled switch suppressing playback and preparation when `false` |

```swift
import SwiftUI
import HapticFeedbackKit

@MainActor
struct FeedbackDemo: View {
    @State private var haptics = HapticServiceImpl()

    var body: some View {
        Button("Success") {
            haptics.notification(.success)
        }
    }
}
```

### Preferences, Accessibility & Hardware
- `HapticFeedbackKit` does not infer preferences from `UIAccessibility.isReduceMotionEnabled`; host apps compose accessibility and user-preference policy explicitly around `isEnabled`.
- Physical iPhone hardware is required to evaluate tactile strength and timing; simulator and unit tests verify event routing and suppression.

---

## 5. Verification & Testing

```bash
export DEVELOPER_DIR="/Applications/Xcode 27.1.app/Contents/Developer"
bash Scripts/lint.sh
swift test -Xswiftc -strict-concurrency=complete
xcodebuild -scheme HapticFeedbackKit \
  -destination 'platform=iOS Simulator,name=iPhone 11,OS=27.0' \
  -derivedDataPath /tmp/HapticTestDerived \
  CODE_SIGNING_ALLOWED=NO \
  SWIFT_STRICT_CONCURRENCY=complete SWIFT_TREAT_WARNINGS_AS_ERRORS=YES test
```

- `Scripts/lint.sh`: `0` violations across `4` Swift files.
- macOS `swift test`: `8/8` passed; iOS Simulator `xcodebuild`: `10/10` passed.

---

## 6. End-to-End Ecosystem Connectivity

```mermaid
flowchart LR
    Haptics["HapticFeedbackKit (v2.0.0)"] --> MyTV["MyTV (Channel & Stream Interactions)"]
    Haptics -.->|Available| ShowBook["ShowBook"]
    Haptics -.->|Available| MD["Motivation Daily"]
```
