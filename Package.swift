// swift-tools-version: 6.3
import PackageDescription

let settings: [SwiftSetting] = [.defaultIsolation(MainActor.self)]
let package = Package(
    name: "WorkspaceKit",
    platforms: [.macOS(.v26), .iOS(.v26)],
    products: [
        .library(name: "WorkspaceCore", targets: ["WorkspaceCore"]),
        .library(name: "WorkspaceKit", targets: ["WorkspaceKit"]),
    ],
    dependencies: [
        .package(path: "Vendor/ActionKit"),
        .package(path: "Vendor/CorporaUI"),
        .package(url: "https://github.com/emmanuel-defreitas/TabBarKit.git", from: "0.1.2"),
        .package(url: "https://github.com/mergesort/Boutique.git", from: "3.1.0"),
        // SQLite 0.17 declares macOS 12 while Bodega 2.1.3 declares macOS 11;
        // pin the compatible release for SwiftPM's platform validator.
        .package(url: "https://github.com/stephencelis/SQLite.swift.git", exact: "0.16.0"),
        .package(url: "https://github.com/SwifterSwift/SwifterSwift.git", from: "8.0.0"),
        .package(url: "https://github.com/emmanuel-defreitas/specular", from: "0.4.0"),
        .package(url: "https://github.com/kevinhermawan/ViewCondition.git", from: "2.0.1"),
    ],
    targets: [
        .target(name: "WorkspaceCore", dependencies: [
            "ActionKit", "CorporaUI", "Boutique", "SwifterSwift",
            .product(name: "Specular", package: "specular"),
            .product(name: "TabRouting", package: "TabBarKit"),
        ], swiftSettings: settings),
        .target(name: "WorkspaceKit", dependencies: [
            "WorkspaceCore", "ViewCondition",
            .product(name: "TabBarKit", package: "TabBarKit"),
        ], swiftSettings: settings),
        .testTarget(name: "WorkspaceKitTests", dependencies: ["WorkspaceCore", "WorkspaceKit"], swiftSettings: settings),
    ]
)
