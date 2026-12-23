// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "flutter_openim_sdk",
    platforms: [
        .iOS("13.0")
    ],
    products: [
        .library(name: "flutter-openim-sdk", targets: ["flutter_openim_sdk"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        // OpenIMSDKCore 3.8.3-hotfix.15, pinned by commit because tags can be moved.
        // Keep in sync with the OpenIMSDKCore version in ../flutter_openim_sdk.podspec.
        .package(
            url: "https://github.com/openimsdk/openim-sdk-core-ios.git",
            revision: "45cd9dcc80f3b41fcaa49664c768713d6b4976bb"
        )
    ],
    targets: [
        .target(
            name: "flutter_openim_sdk",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "OpenIMCore", package: "openim-sdk-core-ios")
            ],
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ],
            linkerSettings: [
                // OpenIMCore is a static Go archive that uses the system DNS resolver.
                .linkedLibrary("resolv")
            ]
        )
    ]
)
