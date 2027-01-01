// swift-tools-version: 5.9
import PackageDescription

// At the root because SwiftPM only looks for a manifest there when a package is added by URL.
let package = Package(
    name: "StreakKit",
    products: [
        .library(name: "StreakKit", targets: ["StreakKit"])
    ],
    targets: [
        .target(name: "StreakKit", path: "swift/Sources/StreakKit"),
        .testTarget(name: "StreakKitTests", dependencies: ["StreakKit"], path: "swift/Tests/StreakKitTests")
    ]
)
