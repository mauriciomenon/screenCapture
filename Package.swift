// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "ScreenCapture",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "ScreenCapture", targets: ["ScreenCapture"])],
    targets: [
        .executableTarget(name: "ScreenCapture"),
        .testTarget(name: "ScreenCaptureTests", dependencies: ["ScreenCapture"])
    ]
)
