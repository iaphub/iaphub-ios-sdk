// swift-tools-version:5.0
import PackageDescription

let package = Package(
    name: "Iaphub",
    platforms: [
        .iOS(.v9)
    ],
    products: [
        .library(
            name: "Iaphub",
            targets: ["Iaphub"]
        ),
    ],
    targets: [
        .target(
            name: "Iaphub",
            path: "Iaphub",
             resources: [
                .process("PrivacyInfo.xcprivacy")
            ]
        )
    ]
)
