// swift-tools-version:6.0
//
// Trial of the template that is archived after its first release
//
// TrialappCore holds everything that needs no AppKit: the command line and the
// process `log`. The tests cover it. Trialapp is the executable: @main and the AppKit
// lifecycle.

import PackageDescription

let package = Package(
    name: "trialapp",
    // sill's floor. A string, because `.v26` does not exist in the
    // PackageDescription of tools 6.0.
    platforms: [.macOS("26.0")],
    products: [
        .executable(name: "trialapp", targets: ["Trialapp"]),
        .library(name: "TrialappCore", targets: ["TrialappCore"])
    ],
    dependencies: [
        // The swift app family's shared library. For an edit that spans both
        // repositories, use `.package(path: "../sill")` and do not commit it.
        .package(url: "https://github.com/akira-toriyama/sill", .upToNextMinor(from: "14.0.0"))
    ],
    targets: [
        .target(
            name: "TrialappCore",
            dependencies: [
                .product(name: "CLIKit", package: "sill"),
                .product(name: "LogKit", package: "sill")
            ]),
        .executableTarget(
            name: "Trialapp",
            dependencies: [
                "TrialappCore",
                .product(name: "CLIKit", package: "sill")
            ]),
        .testTarget(
            name: "TrialappCoreTests",
            dependencies: [
                "TrialappCore",
                .product(name: "CLIKit", package: "sill")
            ])
    ]
)
