import Cocoa
import WidgetSandbox
import WidgetSandboxNova

class NovaTestCase: WidgetTestCase {
    override class func setUp() {
        super.setUp()
        QuickJSBackend.useNovaEverywhere()
        ValidatorPool.shared.drain()
        InProcessRendering.install()
        _ = NSApplication.shared
    }
}
