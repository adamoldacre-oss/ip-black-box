// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "IPBlackBox",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "IPBlackBox",
            path: "Sources/IPBlackBox"
        )
    ]
)
