// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "DesignGuardKit",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(name: "DesignGuardKit", targets: ["DesignGuardKit"])
    ],
    targets: [
        .target(name: "DesignGuardKit"),
        .testTarget(name: "DesignGuardKitTests", dependencies: ["DesignGuardKit"])
    ]
)
