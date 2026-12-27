// swift-tools-version: 6.3
import CompilerPluginSupport
import PackageDescription

let settings: [SwiftSetting] = [.defaultIsolation(MainActor.self)]
let package = Package(
    name: "WorkspaceKit",
    platforms: [.macOS(.v26), .iOS(.v26)],
    products: [
        .library(name: "ActionKit", targets: ["ActionKit"]),
        .library(name: "WorkspaceUI", targets: ["WorkspaceUI"]),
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
        // SFSymbols 3.3 calls String(localized:) (macOS 12+) while still declaring
        // macOS 11, so it cannot compile for macOS; pin the last buildable release.
        .package(url: "https://github.com/Rspoon3/SFSymbols.git", exact: "3.2.1"),
        .package(url: "https://github.com/kevinhermawan/ViewCondition.git", from: "2.0.1"),
        .package(url: "https://github.com/krzysztofzablocki/Inject", from: "1.0.0"),
        .package(url: "https://github.com/siteline/SwiftUI-Introspect.git", from: "27.2.0"),
        .package(url: "https://github.com/divadretlaw/WindowSceneReader.git", from: "3.3.0"),
        .package(url: "https://github.com/exyte/Grid.git", from: "1.5.0"),
        .package(url: "https://github.com/twostraws/Inferno.git", branch: "main"),
        // Builds the documentation site published to GitHub Pages.
        .package(url: "https://github.com/swiftlang/swift-docc-plugin", from: "1.4.0")
    ],
    targets: [
        .macro(name: "ActionKitMacros", dependencies: [
            .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
            .product(name: "SwiftDiagnostics", package: "swift-syntax"),
            .product(name: "SwiftSyntax", package: "swift-syntax"),
            .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
        ]),
        .macro(name: "WorkspaceKitMacros", dependencies: [
            .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
            .product(name: "SwiftDiagnostics", package: "swift-syntax"),
            .product(name: "SwiftSyntax", package: "swift-syntax"),
            .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
        ]),
        .target(name: "ActionKit", dependencies: ["ActionKitMacros"], resources: [.process("Resources")]),
        .target(name: "WorkspaceUI", dependencies: [
            "ActionKit",
            .product(name: "SFSymbols", package: "SFSymbols"),
        ], swiftSettings: [
            .defaultIsolation(MainActor.self),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
        ]),

        .target(name: "WorkspaceCore", dependencies: [
            "ActionKit", "WorkspaceUI", "Boutique", "SwifterSwift",
            .product(name: "TabRouting", package: "TabBarKit"),
        ], swiftSettings: settings),
        .target(name: "WorkspaceKit", dependencies: [
            "WorkspaceCore", "ViewCondition", "WorkspaceKitMacros",
            .product(name: "TabBarKit", package: "TabBarKit"),
            .product(name: "SwiftUIIntrospect", package: "swiftui-introspect"),
            .product(name: "WindowSceneReader", package: "windowscenereader"),
            .product(name: "Inject", package: "Inject"),
            .product(name: "ExyteGrid", package: "Grid"),
            .product(name: "Inferno", package: "Inferno")
        ], swiftSettings: settings),
        .testTarget(name: "ActionKitTests", dependencies: [
            "ActionKit", "ActionKitMacros",
            .product(name: "SwiftSyntaxMacrosTestSupport", package: "swift-syntax"),
        ]),
        .testTarget(name: "WorkspaceMacrosTests", dependencies: [
            "WorkspaceKitMacros",
            .product(name: "SwiftSyntaxMacrosTestSupport", package: "swift-syntax"),
        ]),
        .testTarget(name: "WorkspaceUITests", dependencies: ["WorkspaceUI"], swiftSettings: [
            .defaultIsolation(MainActor.self),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
        ]),
        .testTarget(name: "WorkspaceKitTests", dependencies: ["WorkspaceCore", "WorkspaceKit"], swiftSettings: settings),
    ]
)
