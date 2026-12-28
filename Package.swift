// swift-tools-version: 5.9
import PackageDescription
import AppleProductTypes

let package = Package(
    name: "Moneyverse",
    platforms: [
        .iOS("17.0")
    ],
    products: [
        .iOSApplication(
            name: "Moneyverse",
            targets: ["moneyverse"],
            bundleIdentifier: "com.moneyverse.app",
            teamIdentifier: "",
            displayVersion: "1.0",
            bundleVersion: "1",
            appIcon: .placeholder(icon: .globe),
            accentColor: .presetColor(.yellow),
            supportedDeviceFamilies: [
                .pad,
                .phone
            ],
            supportedInterfaceOrientations: [
                .portrait,
                .landscapeRight,
                .landscapeLeft,
                .portraitUpsideDown(.when(deviceFamilies: [.pad]))
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "moneyverse",
            path: "Moneyverse",
            exclude: ["MoneyverseTests"]
        ),
        .testTarget(
            name: "MoneyverseTests",
            dependencies: ["moneyverse"],
            path: "Moneyverse/MoneyverseTests"
        )
    ]
)
