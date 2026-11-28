// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "ClinicalKit",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
        .watchOS(.v8),
        .tvOS(.v15),
        .visionOS(.v1),
    ],
    products: [
        .library(name: "ClinicalKit", targets: ["ClinicalKit"]),
    ],
    targets: [
        .target(name: "ClinicalKit"),
        .testTarget(name: "ClinicalKitTests", dependencies: ["ClinicalKit"]),
    ]
)
