// swift-tools-version: 6.3
import CompilerPluginSupport
import PackageDescription

let settings: [SwiftSetting] = [.defaultIsolation(MainActor.self)]
let package = Package(
    name: "WorkspaceKit",
    platforms: [.macOS(.v26), .iOS(.v26)],
    products: [
        .library(name: "ActionKit", targets: ["ActionKit"]),
        .library(name: "CorporaUI", targets: ["CorporaUI"]),
        .library(name: "WorkspaceCore", targets: ["WorkspaceCore"]),
        .library(name: "WorkspaceKit", targets: ["WorkspaceKit"]),
    ],
    dependencies: [
        .package(url: "https://github.com/emmanuel-defreitas/TabBarKit.git", from: "0.1.2"),
        .package(url: "https://github.com/mergesort/Boutique.git", from: "3.1.0"),
        // SQLite 0.17 declares macOS 12 while Bodega 2.1.3 declares macOS 11;
        // pin the compatible release for SwiftPM's platform validator.
        .package(url: "https://github.com/stephencelis/SQLite.swift.git", exact: "0.16.0"),
        .package(url: "https://github.com/SwifterSwift/SwifterSwift.git", from: "8.0.0"),
        .package(url: "https://github.com/swiftlang/swift-syntax.git", from: "604.0.0"),
        .package(url: "https://github.com/adrianabelarde/jiggicons-swift", from: "0.2.1"),
        .package(url: "https://github.com/Rspoon3/SFSymbols.git", from: "3.2.1"),
        .package(url: "https://github.com/emmanuel-defreitas/specular", from: "0.4.0"),
        .package(url: "https://github.com/kevinhermawan/ViewCondition.git", from: "2.0.1"),
    ],
    targets: [
        .macro(name: "ActionKitMacros", dependencies: [
            .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
            .product(name: "SwiftDiagnostics", package: "swift-syntax"),
            .product(name: "SwiftSyntax", package: "swift-syntax"),
            .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
        ]),
        .target(name: "ActionKit", dependencies: ["ActionKitMacros"], resources: [.process("Resources")]),
        .target(name: "CorporaUI", dependencies: [
            "ActionKit",
            .product(name: "Jiggicons", package: "jiggicons-swift"),
            .product(name: "SFSymbols", package: "SFSymbols"),
        ], swiftSettings: [
            .defaultIsolation(MainActor.self),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
        ]),
        .target(name: "WorkspaceCore", dependencies: [
            "ActionKit", "CorporaUI", "Boutique", "SwifterSwift",
            .product(name: "Specular", package: "specular"),
            .product(name: "TabRouting", package: "TabBarKit"),
        ], swiftSettings: settings),
        .target(name: "WorkspaceKit", dependencies: [
            "WorkspaceCore", "ViewCondition",
            .product(name: "TabBarKit", package: "TabBarKit"),
        ], swiftSettings: settings),
        .testTarget(name: "ActionKitTests", dependencies: [
            "ActionKit", "ActionKitMacros",
            .product(name: "SwiftSyntaxMacrosTestSupport", package: "swift-syntax"),
        ]),
        .testTarget(name: "CorporaUITests", dependencies: ["CorporaUI"], swiftSettings: [
            .defaultIsolation(MainActor.self),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
        ]),
        .testTarget(name: "WorkspaceKitTests", dependencies: ["WorkspaceCore", "WorkspaceKit"], swiftSettings: settings),
    ]
)
