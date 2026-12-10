// swift-tools-version: 6.2
import PackageDescription

let concurrency: [SwiftSetting] = [.enableUpcomingFeature("ApproachableConcurrency")]

let package = Package(
    name: "Vigil",
    platforms: [.macOS("26.0")],
    products: [.executable(name: "Vigil", targets: ["Vigil"])],
    targets: [
        .target(name: "VigilDomain", swiftSettings: concurrency),
        .target(name: "VigilApplication", dependencies: ["VigilDomain"], swiftSettings: concurrency),
        .target(name: "VigilInfrastructure", dependencies: ["VigilDomain"], swiftSettings: concurrency),
        .executableTarget(
            name: "Vigil",
            dependencies: ["VigilDomain", "VigilApplication", "VigilInfrastructure"],
            swiftSettings: concurrency + [.defaultIsolation(MainActor.self)]
        ),
        .testTarget(
            name: "VigilApplicationTests",
            dependencies: ["VigilApplication", "VigilDomain"],
            swiftSettings: concurrency
        ),
    ]
)
