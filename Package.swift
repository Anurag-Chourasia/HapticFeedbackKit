// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "HapticFeedbackKit",
    platforms: [.iOS(.v15)],
    products: [.library(name: "HapticFeedbackKit", targets: ["HapticFeedbackKit"])],
    targets: [
        .target(name: "HapticFeedbackKit"),
        .testTarget(name: "HapticFeedbackKitTests", dependencies: ["HapticFeedbackKit"])
    ]
)
