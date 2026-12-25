// swift-tools-version:5.9

import PackageDescription
import Foundation

#if os(macOS)
let portableOnly = Context.environment["LOOM_PORTABLE"] == "1"
#else
let portableOnly = true
#endif
let policyOnly = portableOnly && (Context.environment["TELEGRAM_ENGINE"] ?? "").isEmpty

let mozjpegLibraryPath = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("../../core-xprojects/Mozjpeg/build").standardized.path

let deps: [(String, String)] = [
    ("SharedCore", "../SharedCore"),
    ("InputDataUI", "../InputDataUI"),
    ("HostedRows", "../HostedRows"),
    ("TelegramContext", "../TelegramContext"),
    ("TelegramTheme", "../TelegramTheme"),
    ("ChatModeTypes", "../ChatModeTypes"),
    ("LockdownMode", "../LockdownMode"),
]

let macTestDependencies: [Target.Dependency] = [
    .product(name: "PlatformMac", package: "PlatformMac"),
    .product(name: "PlatformServices", package: "PlatformServices"),
    .product(name: "WidgetRenderContract", package: "WidgetRenderXPC"),
    .product(name: "WidgetRenderServer", package: "WidgetRenderXPC", condition: nil),
    .product(name: "LiteHTML", package: "twidget", condition: nil),
    .product(name: "TwidgetRenderer", package: "twidget", condition: nil),
    .product(name: "WidgetSandboxNova", package: "WidgetSandbox", condition: nil),
]
let macTests = [
    "AllWidgetsOpenTests.swift", "BotDocumentAnimationTests.swift", "CanvasGradientLifetimeTests.swift", "ChipClickTests.swift",
    "HTMLDemoChatLifetimeTests.swift", "InProcessRenderer.swift", "LongArticleTests.swift", "NovaTestCase.swift", "RedTeamRendererTests.swift",
    "RemoteDocumentTests.swift", "WebKitBubbleTests.swift", "WidgetFeedFixture.swift", "WidgetPassivePreviewTests.swift",
    "WidgetPointerStateTests.swift", "WidgetResizePresentationTests.swift", "WidgetTextSelectionWindowTests.swift",
    "WidgetWalletHostTests.swift", "WidgetWindowVisibilityTests.swift",
]

let package = Package(
    name: "HTMLBubbles",
    platforms: [.macOS(.v10_13)],
    products: policyOnly ? [] : [
        .library(name: "HTMLBubbles", targets: ["HTMLBubbles"]),
    ],
    dependencies: policyOnly ? [] : [
        .package(name: "WidgetSandbox", path: "../../third-party/widget-sandbox"),
        .package(name: "PlatformServices", path: "../PlatformServices"),
        .package(name: "WidgetRenderXPC", path: "../WidgetRenderXPC"),
        .package(name: "LoomTelegram", path: "../LoomTelegram"),
        .package(name: "Loom", path: "../Loom"),
    ] + deps.map { .package(name: $0.0, path: $0.1) } + (portableOnly ? [] : [
        .package(name: "twidget", path: "../../third-party/twidget"),
        .package(name: "PlatformMac", path: "../PlatformMac"),
    ]),
    targets: [
        .target(name: "HTMLBubblePolicy"),
        .testTarget(name: "HTMLBubblePolicyTests", dependencies: ["HTMLBubblePolicy"]),
    ] + (policyOnly ? [] : [
        .target(
            name: "HTMLBubbles",
            dependencies: [
                "HTMLBubblePolicy",
                .product(name: "PlatformServices", package: "PlatformServices"),
                .product(name: "WidgetSandbox", package: "WidgetSandbox", condition: nil),
                .product(name: "WidgetRenderXPC", package: "WidgetRenderXPC", condition: nil),
                .product(name: "LoomUI", package: "Loom"),
                .product(name: "LoomCore", package: "Loom", condition: nil),
                .product(name: "LoomAssetClient", package: "Loom"),
                .product(name: "LoomAssetWire", package: "Loom"),
            ] + deps.map { .product(name: $0.0, package: $0.0, condition: nil) },
            path: "Sources/HTMLBubbles",
            exclude: ["Loom"],
            plugins: [.plugin(name: "LoomScreensPlugin", package: "LoomTelegram")]),
        .testTarget(
            name: "HTMLBubblesTests",
            dependencies: [
                "HTMLBubbles",
                "HTMLBubblePolicy",
                .product(name: "ChatModeTypes", package: "ChatModeTypes"),
                .product(name: "LockdownMode", package: "LockdownMode"),
                .product(name: "WidgetSandbox", package: "WidgetSandbox"),
                .product(name: "TelegramTheme", package: "TelegramTheme", condition: nil),
                .product(name: "SharedCore", package: "SharedCore"), .product(name: "LoomUI", package: "Loom"),
            ] + (portableOnly ? [] : macTestDependencies),
            path: "Tests/HTMLBubblesTests",
            exclude: ["Fixtures"] + (portableOnly ? macTests : []),
            linkerSettings: portableOnly ? [] : [.unsafeFlags(["-L" + mozjpegLibraryPath, "-ljpeg"])]),
    ])
)
