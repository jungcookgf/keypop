// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Keypop",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "Keypop", path: "Sources/Keypop")
    ]
)
