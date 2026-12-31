// swift-tools-version: 5.10
import PackageDescription

// StelarCore: reguli pure, deterministe. StelarRegie: ce se vede în fiecare cadru, tot fără SpriteKit, ca să poată fi verificat pe Linux.
// StelarJoc: jocul de ceas (un singur punct de intrare, StelarRootView). StelarTelefon: ecranul de pe iPhone.
var products: [Product] = [.library(name: "StelarCore", targets: ["StelarCore"])]
var targets: [Target] = [
    .target(name: "StelarCore", resources: [.copy("Resources/date")]),
    .target(name: "StelarRegie", dependencies: ["StelarCore"], resources: [.copy("Resources/shadere")]),
    .executableTarget(name: "stelar-tool", dependencies: ["StelarCore", "StelarRegie"]),
    .testTarget(name: "StelarCoreTests", dependencies: ["StelarCore", "StelarRegie"]),
]
#if os(macOS)
products += [.library(name: "StelarJoc", targets: ["StelarJoc"]), .library(name: "StelarTelefon", targets: ["StelarTelefon"])]
targets += [
    .target(name: "StelarJoc", dependencies: ["StelarCore", "StelarRegie"], resources: [.copy("Resources/Arta"), .copy("Resources/Sunete")]),
    .target(name: "StelarTelefon", dependencies: ["StelarCore"]),
    .executableTarget(name: "stelar-poze", dependencies: ["StelarCore", "StelarJoc", "StelarRegie"]),
]
#endif

let package = Package(name: "Stelar", platforms: [.iOS(.v17), .watchOS(.v10), .macOS(.v14)], products: products, targets: targets)
