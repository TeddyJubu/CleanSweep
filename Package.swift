// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CleanSweep",
    platforms: [
        .macOS(.v15) // macOS Sequoia 15
    ],
    products: [
        .executable(
            name: "CleanSweep",
            targets: ["CleanSweep"]
        )
    ],
    dependencies: [
        // Add any additional dependencies here if needed
    ],
    targets: [
        .executableTarget(
            name: "CleanSweep",
            dependencies: []
        ),
        .testTarget(
            name: "CleanSweepTests",
            dependencies: ["CleanSweep"]
        )
    ]
)
