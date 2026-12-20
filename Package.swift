// swift-tools-version:5.9
// Narosma – a free, open source self-check for office workflows on macOS.
// Build the finished app with: ./scripts/build_app.sh

import PackageDescription

let package = Package(
    name: "Narosma",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "Narosma",
            path: "Sources/Narosma"
        )
    ]
)
