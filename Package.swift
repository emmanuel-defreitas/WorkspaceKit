// swift-tools-version: 6.4
import PackageDescription

let settings: [SwiftSetting] = [.defaultIsolation(MainActor.self)]
let package = Package(
    name: "WorkspaceKit",
    platforms: [.macOS(.v27), .iOS(.v27)],
    products: [
        .library(name: "WorkspaceCore", targets: ["WorkspaceCore"]),
        .library(name: "WorkspaceKit", targets: ["WorkspaceKit"]),
    ],
    dependencies: [
        .package(path: "Vendor/ActionKit"),
        .package(path: "Vendor/CorporaUI"),
        .package(url: "https://github.com/emmanuel-defreitas/TabBarKit.git", from: "0.1.0"),
        .package(url: "https://github.com/mergesort/Boutique.git", from: "3.1.0"),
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
