// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "swiftcsv-SwiftCSV",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "SwiftCSV", targets: ["SwiftCSV"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ascii", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4180", branch: "main"),
    ],
    targets: [
        .target(
            name: "SwiftCSV",
            dependencies: [
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 4180", package: "ietf-rfc-4180"),
            ],
            path: "SwiftCSV",
            resources: [
                .process("Resources/PrivacyInfo.xcprivacy")
            ]
        ),
        .testTarget(
            name: "SwiftCSVTests",
            dependencies: [
                .target(name: "SwiftCSV")
            ],
            path: "SwiftCSVTests",
            resources: [
                .copy("TestData")
            ]
        ),
        .testTarget(
            name: "SwiftCSV Adapter Tests",
            dependencies: [
                .target(name: "SwiftCSV")
            ],
            path: "Tests/SwiftCSV Adapter Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
