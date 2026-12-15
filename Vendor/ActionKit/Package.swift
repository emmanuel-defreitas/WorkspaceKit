// swift-tools-version: 6.2

import CompilerPluginSupport
import PackageDescription

let package = Package(
    name: "ActionKit",
    platforms: [.macOS(.v26), .iOS(.v26)],
    products: [
        .library(name: "ActionKit", targets: ["ActionKit"]),
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-syntax.git", from: "604.0.0"),
    ],
    targets: [
        // The types an action is described with, and the macros that declare one.
        // Its resources are the cuelume cues, rendered to audio files.
        .target(
            name: "ActionKit",
            dependencies: ["ActionKitMacros"],
            resources: [.process("Resources")]
        ),

        // The compiler plugin that expands the macros. It runs on the Mac doing the build.
        .macro(
            name: "ActionKitMacros",
            dependencies: [
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
                .product(name: "SwiftDiagnostics", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
            ]
        ),

        .testTarget(
            name: "ActionKitTests",
            dependencies: [
                "ActionKit",
                "ActionKitMacros",
                .product(name: "SwiftSyntaxMacrosTestSupport", package: "swift-syntax"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)
