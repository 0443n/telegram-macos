import LoomUI
import WidgetSandbox
import XCTest
@testable import HTMLBubbles

final class UnavailableWidgetTests: WidgetTestCase {
    private let appearance = HTMLBubbleAppearance(key: "unavailable", css: "", dark: false, incoming: true)

    func testBubbleShowsThePlaceholderWhileThereIsNoWidgetService() throws {
        try XCTSkipIf(TwidgetRemoteRendering.isAvailable || TwidgetRemoteRendering.inProcess != nil, "a renderer is installed")
        let state = HTMLBubbleState(html: "<p>widget</p>", outgoing: false, engine: .twidget, selfContained: true)
        let bubble = try XCTUnwrap(HTMLInteractiveBubble())
        bubble.view.frame = CGRect(x: 0, y: 0, width: 300, height: 200)
        var reported: CGSize?
        bubble.onContentChanged = { size, _ in reported = size }
        bubble.update(state: state, appearance: appearance, maxWidth: 300)
        let host = try XCTUnwrap(state.twidgetBubble(appearance: appearance, width: 300).ensureHost())
        XCTAssertTrue(host.rendererObject is TwidgetUnavailableRenderer)

        pump { host.diagnostics.height == TwidgetUnavailableRenderer.height }
        bubble.view.updateNow()

        let surface = try XCTUnwrap(state.twidgetSurface as? LoomPlatformView)
        XCTAssertTrue(surface.isDescendant(of: bubble.view))
        XCTAssertEqual(reported?.height, TwidgetUnavailableRenderer.height)
        XCTAssertFalse(HTMLInteractiveBubble.hasSelection(in: bubble.view))
    }

    func testPassivePreviewOwnsTheWidgetItShows() throws {
        let state = HTMLBubbleState(html: "<p>preview</p>", outgoing: false, engine: .twidget, selfContained: true)
        state.widgetPreview = true
        let preview = try XCTUnwrap(HTMLPassivePreview(state: state, appearance: appearance))
        preview.update(displaySize: CGSize(width: 160, height: 240), viewport: CGSize(width: 400, height: 600))
        XCTAssertEqual(preview.view.frame.size, CGSize(width: 160, height: 240))
        XCTAssertTrue(state.twidgetHostChangedOwner === preview)
        XCTAssertNil(HTMLPassivePreview(state: state, appearance: appearance))
    }
}
