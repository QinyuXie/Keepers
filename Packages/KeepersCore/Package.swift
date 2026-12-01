// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "KeepersCore",
    platforms: [.iOS(.v26)],
    products: [
        .library(name: "KeepersCore", targets: ["KeepersCore"])
    ],
    targets: [
        .target(name: "KeepersCore"),
        .testTarget(name: "KeepersCoreTests", dependencies: ["KeepersCore"])
    ],
    swiftLanguageModes: [.v6]
)
