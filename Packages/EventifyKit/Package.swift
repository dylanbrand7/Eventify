// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "EventifyKit",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "EventifyKit", targets: ["EventifyKit"])
    ],
    targets: [
        .target(name: "EventifyKit"),
        .testTarget(
            name: "EventifyKitTests",
            dependencies: ["EventifyKit"],
            resources: [.copy("Samples")]
        ),
    ]
)
