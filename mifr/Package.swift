// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MIFR",
    platforms: [
        .macOS(.v13),
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "MIFR",
            targets: ["MIFR"]
        ),
        .executable(
            name: "mifr",
            targets: ["MIFRCLI"]
        ),
    ],
    dependencies: [
        // No external dependencies for core functionality
    ],
    targets: [
        .target(
            name: "MIFR",
            dependencies: [],
            path: "Sources/MIFR"
        ),
        .testTarget(
            name: "MIFRTests",
            dependencies: ["MIFR"],
            path: "Tests/MIFRTests"
        ),
        .executableTarget(
            name: "MIFRCLI",
            dependencies: ["MIFR"],
            path: "Sources/MIFRCLI"
        ),
    ]
) 