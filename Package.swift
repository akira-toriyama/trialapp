// swift-tools-version:6.0
//
// Empty macOS app that does nothing yet
//
// MyappCore holds everything that needs no AppKit: the command line and the
// process `log`. The tests cover it. Myapp is the executable: @main and the AppKit
// lifecycle.

import PackageDescription

let package = Package(
    name: "myapp",
    // sill's floor. A string, because `.v26` does not exist in the
    // PackageDescription of tools 6.0.
    platforms: [.macOS("26.0")],
    products: [
        .executable(name: "myapp", targets: ["Myapp"]),
        .library(name: "MyappCore", targets: ["MyappCore"])
    ],
    dependencies: [
        // The swift app family's shared library. For an edit that spans both
        // repositories, use `.package(path: "../sill")` and do not commit it.
        .package(url: "https://github.com/akira-toriyama/sill", .upToNextMinor(from: "14.0.0"))
    ],
    targets: [
        .target(
            name: "MyappCore",
            dependencies: [
                .product(name: "CLIKit", package: "sill"),
                .product(name: "LogKit", package: "sill")
            ]),
        .executableTarget(
            name: "Myapp",
            dependencies: [
                "MyappCore",
                .product(name: "CLIKit", package: "sill")
            ]),
        .testTarget(
            name: "MyappCoreTests",
            dependencies: [
                "MyappCore",
                .product(name: "CLIKit", package: "sill")
            ])
    ]
)
