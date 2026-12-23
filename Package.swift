// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "CatalogKit",
    platforms: [.macOS(.v12)],
    products: [
        .library(name: "CatalogKit", targets: ["CatalogKit"]),
    ],
    targets: [
        .systemLibrary(name: "CQuartzCore", path: "Sources/CLibs/CQuartzCore"),

        // Each libC*.a is the .tbd stub of the private framework it's named for
        .binaryTarget(name: "CCoreUI", path: "Sources/CLibs/CCoreUI.xcframework"),
        .binaryTarget(name: "CCoreSVG", path: "Sources/CLibs/CCoreSVG.xcframework"),
        .binaryTarget(name: "CTextureIO", path: "Sources/CLibs/CTextureIO.xcframework"),
        .binaryTarget(name: "CBom", path: "Sources/CLibs/CBom.xcframework"),

        // Weak-linked: every symbol CatalogKit uses from it is API_AVAILABLE(macos(26.0)) or later
        .binaryTarget(name: "CIconRendering", path: "Sources/CLibs/CIconRendering.xcframework"),

        .target(
            name: "CatalogKit",
            dependencies: ["CCoreUI", "CBom", "CQuartzCore", "CCoreSVG", "CTextureIO", "CIconRendering"]
        ),
    ],
    swiftLanguageModes: [.v5]
)
