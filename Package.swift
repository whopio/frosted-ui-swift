// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FrostedUI",
    platforms: [.iOS(.v17), .macOS(.v15)],
    products: [
        .library(name: "FrostedUI", targets: ["FrostedUI", "FrostedUICore"]),
        .library(name: "FrostedUICore", targets: ["FrostedUICore"]),
    ],
    targets: [
        .binaryTarget(
            name: "FrostedUICore",
            url: "https://github.com/whopio/frosted-ui-swift/releases/download/0.10.0/FrostedUICore.xcframework.zip",
            checksum: "94786563784a751c90f446ee6aa18ce55f22764837af76eb81724e5e0cb6743e"
        ),
        .binaryTarget(
            name: "FrostedUI",
            url: "https://github.com/whopio/frosted-ui-swift/releases/download/0.10.0/FrostedUI.xcframework.zip",
            checksum: "a4cd0d4d1c020771eab5d9ee9f846686df276497c453a7470070d51f4328c505"
        ),
    ]
)
