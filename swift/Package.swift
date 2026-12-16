// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "StreakKit",
    products: [
        .library(name: "StreakKit", targets: ["StreakKit"])
    ],
    targets: [
        .target(name: "StreakKit"),
        .testTarget(name: "StreakKitTests", dependencies: ["StreakKit"])
    ]
)
