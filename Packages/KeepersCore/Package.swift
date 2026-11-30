// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "KeepersCore",
    products: [
        .library(name: "KeepersCore", targets: ["KeepersCore"])
    ],
    targets: [
        .target(name: "KeepersCore"),
        .testTarget(name: "KeepersCoreTests", dependencies: ["KeepersCore"])
    ],
    swiftLanguageModes: [.v6]
)
