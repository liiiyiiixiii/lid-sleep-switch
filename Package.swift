// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LidSleepSwitch",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "LidSleepSwitch", targets: ["LidSleepSwitch"])
    ],
    targets: [
        // Domain logic: pmset parsing, privileged command building, CLI parsing.
        .target(
            name: "LidSleepCore",
            path: "Sources/LidSleepCore"
        ),
        // The AppKit application (also provides the CLI entry points).
        .executableTarget(
            name: "LidSleepSwitch",
            dependencies: ["LidSleepCore"],
            path: "Sources/LidSleepSwitch",
            // Copied into the .app bundle by scripts/build-app.sh, so the
            // package does not need to process them as SPM resources.
            exclude: ["Resources"]
        ),
        // Dependency-free check runner (see `make test`).
        .executableTarget(
            name: "LidSleepChecks",
            dependencies: ["LidSleepCore"],
            path: "Tests/LidSleepChecks"
        ),
    ]
)
