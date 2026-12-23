// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "itu-t-t-81",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "ITU T T 81", targets: ["ITU T T 81"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/bit", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/fourier", branch: "main"),
        .package(url: "https://github.com/rule-codes/huffman", branch: "main"),
        .package(url: "https://github.com/rule-codes/itu-t-t", branch: "main"),
    ],
    targets: [
        .target(
            name: "ITU T T 81",
            dependencies: [
                .product(name: "Bit Pattern", package: "bit"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Fourier", package: "fourier"),
                .product(name: "Huffman", package: "huffman"),
                .product(name: "ITU T T", package: "itu-t-t"),
            ]
        ),
        .testTarget(
            name: "ITU T T 81 Tests",
            dependencies: [
                .target(name: "ITU T T 81")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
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
