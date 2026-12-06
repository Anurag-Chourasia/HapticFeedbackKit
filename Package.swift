// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "HapticFeedbackKit",
    platforms: [.iOS(.v16), .macOS(.v14)],
    products: [.library(name: "HapticFeedbackKit", targets: ["HapticFeedbackKit"])],
    targets: [
        .target(name: "HapticFeedbackKit"),
        .testTarget(name: "HapticFeedbackKitTests", dependencies: ["HapticFeedbackKit"])
    ],
    swiftLanguageModes: [.v6]
)
