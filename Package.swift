// swift-tools-version: 6.0
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableExperimentalFeature("StrictConcurrency"),
    .enableUpcomingFeature("ExistentialAny"),
]

let package = Package(
    name: "WhoopKit",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "WhoopCore", targets: ["WhoopCore"]),
        .executable(name: "whoop", targets: ["WhoopCLI"]),
        .executable(name: "whoop-tui", targets: ["WhoopTUI"]),
        .executable(name: "whoop-mcp", targets: ["WhoopMCP"]),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser.git", from: "1.5.0"),
        .package(url: "https://github.com/modelcontextprotocol/swift-sdk.git", from: "0.10.0"),
        .package(url: "https://github.com/apple/swift-log.git", from: "1.6.0"),
        .package(url: "https://github.com/swift-server/swift-service-lifecycle.git", from: "2.6.0"),
    ],
    targets: [
        .target(
            name: "WhoopCore",
            dependencies: [
                .product(name: "Logging", package: "swift-log"),
            ],
            path: "Sources/WhoopCore",
            swiftSettings: swiftSettings
        ),
        .executableTarget(
            name: "WhoopCLI",
            dependencies: [
                "WhoopCore",
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
            ],
            path: "Sources/WhoopCLI",
            swiftSettings: swiftSettings
        ),
        .executableTarget(
            name: "WhoopTUI",
            dependencies: [
                "WhoopCore",
            ],
            path: "Sources/WhoopTUI",
            swiftSettings: swiftSettings
        ),
        .executableTarget(
            name: "WhoopMCP",
            dependencies: [
                "WhoopCore",
                .product(name: "MCP", package: "swift-sdk"),
                .product(name: "ServiceLifecycle", package: "swift-service-lifecycle"),
                .product(name: "Logging", package: "swift-log"),
            ],
            path: "Sources/WhoopMCP",
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "WhoopCoreTests",
            dependencies: ["WhoopCore"],
            path: "Tests/WhoopCoreTests"
        ),
    ]
)
