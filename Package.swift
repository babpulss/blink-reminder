// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "BlinkReminder",
    platforms: [.macOS(.v12)],
    targets: [
        .executableTarget(
            name: "BlinkReminder",
            path: "Sources/BlinkReminder",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "BlinkReminderTests",
            dependencies: ["BlinkReminder"],
            path: "Tests/BlinkReminderTests",
            swiftSettings: [.swiftLanguageMode(.v5)]
        )
    ]
)
