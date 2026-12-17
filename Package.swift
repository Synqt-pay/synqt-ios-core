// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "SynqtCore",
    // macOS only so the package builds and its tests run on a Mac; the payment sheet (synqt-ios-ui) is presented on iOS.
    platforms: [.iOS(.v15), .macOS(.v12)],
    // The SYNQT payins models and client, with no UI. The payment sheet is in synqt-ios-ui, which depends on this.
    products: [.library(name: "SynqtCore", targets: ["SynqtCore"])],
    targets: [
        .target(name: "SynqtCore"),
        .testTarget(name: "SynqtCoreTests", dependencies: ["SynqtCore"]),
    ]
)
