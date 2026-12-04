// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "TaskPersistence",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "TaskPersistence",
            targets: ["TaskPersistence"]
        )
    ],
    targets: [
        .target(
            name: "TaskPersistence"
        )
    ]
)
