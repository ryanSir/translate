// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "EurekaTranslator",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "EurekaTranslator", targets: ["EurekaTranslator"])
    ],
    targets: [
        .executableTarget(
            name: "EurekaTranslator",
            path: "Sources/EurekaTranslator"
        ),
        .testTarget(
            name: "EurekaTranslatorTests",
            dependencies: ["EurekaTranslator"],
            path: "Tests/EurekaTranslatorTests"
        )
    ]
)
