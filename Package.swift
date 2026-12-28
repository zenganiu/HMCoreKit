// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "HMCoreKit",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "HMCoreKit",
            targets: ["HMCoreKit"]
        )
    ],
    targets: [
        .target(
            name: "HMCoreKit",
            path: "Sources"
        ),
        .testTarget(
            name: "HMCoreKitTests",
            dependencies: ["HMCoreKit"],
            path: "HMCoreKitTests",
            exclude: ["Info.plist"]
        )
    ],
    swiftLanguageVersions: [.v5]
)