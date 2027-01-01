// swift-tools-version: 6.2
import PackageDescription

let package = Package(
  name: "VowelwoodCore",
  platforms: [.iOS(.v26), .macOS(.v26)],
  products: [
    .library(name: "VowelwoodCore", targets: ["VowelwoodCore"])
  ],
  targets: [
    .target(name: "VowelwoodCore", resources: [.copy("Resources/words.dawg")]),
    .testTarget(name: "VowelwoodCoreTests", dependencies: ["VowelwoodCore"]),
  ]
)
