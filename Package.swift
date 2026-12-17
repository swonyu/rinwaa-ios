// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RinwaaCore",
    platforms: [.iOS(.v17), .macOS(.v13)],
    products: [.library(name: "RinwaaCore", targets: ["RinwaaCore"])],
    targets: [
        .target(name: "RinwaaCore", path: "Core"),
        .testTarget(name: "RinwaaCoreTests", dependencies: ["RinwaaCore"], path: "Tests/CoreTests")
    ],
    swiftLanguageVersions: [.v5]
)
