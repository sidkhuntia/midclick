// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "MidClick",
    platforms: [.macOS(.v13)],
    products: [.executable(name: "MidClick", targets: ["MidClick"])],
    targets: [
        // Thin C shim that loads Apple's private MultitouchSupport at runtime.
        .target(name: "CMultitouch"),
        .target(name: "MidClickKit", dependencies: ["CMultitouch"]),
        .executableTarget(name: "MidClick", dependencies: ["MidClickKit"]),
        .testTarget(name: "MidClickKitTests", dependencies: ["MidClickKit"]),
    ]
)
