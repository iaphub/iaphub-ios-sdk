// swift-tools-version:5.3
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
