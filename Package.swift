// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "NavigationKit",
    platforms: [
        .iOS(.v14)
    ],
    products: [
        .library(
            name: "NavigationKit",
            targets: ["NavigationKit"]
        )
    ],
    dependencies: [],
    targets: [
        .target(
            name: "NavigationKit",
            dependencies: [],
            path: "Sources/NavigationKit"
        ),
        .testTarget(
            name: "NavigationKitTests",
            dependencies: ["NavigationKit"],
            path: "Tests/NavigationKitTests"
        )
    ]
)
