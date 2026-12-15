// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "5PicFind",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "5PicFind", targets: ["FivePicFind"])
    ],
    targets: [
        .executableTarget(
            name: "FivePicFind",
            path: "Sources/FivePicFind"
        )
    ]
)
