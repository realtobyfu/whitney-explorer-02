import ProjectDescription

let project = Project(
    name: "whitney-explorer-2",
    settings: .settings(
        base: ["SWIFT_VERSION": "6.2"]
    ),
    targets: [
        .target(
            name: "whitney-explorer-2",
            destinations: .iOS,
            product: .app,
            bundleId: "dev.tuist.whitney-explorer-2",
            infoPlist: .extendingDefault(
                with: [
                    "UILaunchScreen": [
                        "UIColorName": "",
                        "UIImageName": "",
                    ],
                ]
            ),
            buildableFolders: [
                "whitney-explorer-2/Sources",
                "whitney-explorer-2/Resources",
            ],
            dependencies: []
        ),
        .target(
            name: "whitney-explorer-2Tests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "dev.tuist.whitney-explorer-2Tests",
            infoPlist: .default,
            buildableFolders: [
                "whitney-explorer-2/Tests"
            ],
            dependencies: [.target(name: "whitney-explorer-2")]
        ),
    ]
)
