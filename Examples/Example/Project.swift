import ProjectDescription

let project = Project(
    name: "Example",
    // Reference the repository root as a local Swift package so library edits
    // show up in the example immediately.
    packages: [
        .package(path: "../.."),
        .package(url: "https://github.com/krzysztofzablocki/Inject", from: "1.0.0"),
    ],
    settings: .settings(base: [
        "MARKETING_VERSION": "0.1.0",
        "CURRENT_PROJECT_VERSION": "1",
        "SWIFT_VERSION": "6.2",
        "SWIFT_DEFAULT_ACTOR_ISOLATION": "MainActor",
        "ENABLE_USER_SCRIPT_SANDBOXING": "YES",
    ]),
    targets: [
        .target(
            name: "Example",
            destinations: .macOS,
            product: .app,
            bundleId: "co.exegia.WorkspaceKit.Example",
            deploymentTargets: .macOS("26.0"),
            infoPlist: .extendingDefault(with: [:]),
            buildableFolders: ["Sources"],
            dependencies: [
                .package(product: "WorkspaceKit"),
                .package(product: "WorkspaceCore"),
                .package(product: "WorkspaceUI"),
                .package(product: "Inject"),
            ]
        ),
    ]
)
