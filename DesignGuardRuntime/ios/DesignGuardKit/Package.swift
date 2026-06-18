// swift-tools-version: 5.9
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
