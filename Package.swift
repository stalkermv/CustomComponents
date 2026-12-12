// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

struct Component {
    static let sharedDependencies: [Target.Dependency] = [
        .product(name: "SwiftHelpers", package: "SwiftHelpers"),
        .product(name: "SwiftUIHelpers", package: "SwiftUIHelpers"),
        .product(name: "SwiftUIBackports", package: "SwiftUIBackports"),
    ]

    let name: String
    let dependencies: [Target.Dependency]

    init(name: String, dependencies: [Target.Dependency] = sharedDependencies) {
        self.name = name
        self.dependencies = dependencies
    }
}

let components: [Component] = [
    Component(name: "AsyncButton"),
    Component(name: "CustomCell"),
    Component(name: "CustomPicker"),
    Component(name: "CustomSection"),
    Component(name: "CustomStepper"),
    Component(name: "CustomContentUnavailableView"),
    Component(name: "CustomTextField"),
    Component(name: "DynamicScroll")
]

let package = Package(
    name: "CustomComponents",
    platforms: [.macOS(.v14), .iOS(.v17), .tvOS(.v17), .watchOS(.v10), .macCatalyst(.v17)],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(name: "CustomComponents", targets: ["CustomComponents"]),
    ],
    dependencies: [
        .package(url: "https://github.com/stalkermv/SwiftHelpers.git", from: "2.0.0-beta.1"),
        .package(url: "https://github.com/stalkermv/SwiftUIHelpers.git", from: "2.0.0-beta.3"),
        .package(url: "https://github.com/stalkermv/SwiftUIBackports.git", from: "2.0.0-beta.1"),
        // Documentation generation
        .package(url: "https://github.com/apple/swift-docc-plugin", from: "1.4.0"),
    ]
)

let umbrella: Target = .target(name: "CustomComponents", dependencies: components.map { .target(name: $0.name) })
/// Hosting and synchronization helpers shared by the tests; not part of any product.
let testSupport: Target = .target(name: "TestSupport", path: "Tests/TestSupport")
let componentsTargets: [Target] = components.map { component in
    .target(name: component.name, dependencies: component.dependencies)
}

/// Components with tests of their own list them here.
let componentTestTargets: [Target] = [
    .testTarget(name: "AsyncButtonTests", dependencies: ["AsyncButton", "TestSupport"]),
    .testTarget(name: "CustomPickerTests", dependencies: ["CustomPicker"]),
    .testTarget(name: "DynamicScrollTests", dependencies: ["DynamicScroll", "TestSupport"]),
    .testTarget(name: "CustomCellTests", dependencies: ["CustomCell"]),
    .testTarget(name: "CustomStepperTests", dependencies: ["CustomStepper", "TestSupport"]),
    .testTarget(name: "CustomTextFieldTests", dependencies: ["CustomTextField", "TestSupport"]),
    .testTarget(name: "CustomSectionTests", dependencies: ["CustomSection", "TestSupport"]),
    .testTarget(name: "CustomComponentsImportTests", dependencies: ["CustomComponents"]),
]

package.targets = [umbrella, testSupport] + componentsTargets + componentTestTargets
