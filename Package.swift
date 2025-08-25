// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "CleanSweepApp",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "CleanSweepApp", targets: ["CleanSweepApp"])
    ],
    targets: [
        .executableTarget(
            name: "CleanSweepApp",
            dependencies: [],
            resources: [
                .process("GeneratedAssets")
            ]
        )
    ]
)
