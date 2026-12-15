// swift-tools-version: 6.2

import PackageDescription

/// The settings the app builds with, so a view moved here from the app compiles as it did:
/// everything is on the main actor unless it says otherwise.
let settings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "CorporaUI",
    platforms: [.macOS(.v26), .iOS(.v26)],
    products: [
        .library(name: "CorporaUI", targets: ["CorporaUI"]),
    ],
    dependencies: [
        // The sounds a button plays.
        .package(path: "../ActionKit"),
        .package(url: "https://github.com/adrianabelarde/jiggicons-swift", from: "0.2.1"),
        .package(url: "https://github.com/Rspoon3/SFSymbols.git", from: "3.2.1"),
    ],
    targets: [
        // The components, the icons they draw and the tokens they are measured with.
        .target(
            name: "CorporaUI",
            dependencies: [
                "ActionKit",
                .product(name: "Jiggicons", package: "jiggicons-swift"),
                .product(name: "SFSymbols", package: "SFSymbols"),
            ],
            swiftSettings: settings
        ),

        .testTarget(
            name: "CorporaUITests",
            dependencies: ["CorporaUI"],
            swiftSettings: settings
        ),
    ],
    swiftLanguageModes: [.v5]
)
