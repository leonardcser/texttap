@testable import TextTap
import Cocoa
import XCTest

final class HotkeyTests: XCTestCase {
    @MainActor
    func testFilterRespondsWhileMainThreadIsBlocked() throws {
        try XCTSkipUnless(AXIsProcessTrusted(), "Requires Accessibility permission")
        let hotkey = Hotkey(config: HotkeyConfig()) { _ in }
        guard hotkey.install() else { return XCTFail("Could not install keyboard filter") }
        defer { hotkey.uninstall() }

        // Exercise the actual worker without posting a key to another app.
        let escape = try XCTUnwrap(CGEvent(keyboardEventSource: nil, virtualKey: 0x35, keyDown: true))
        let done = DispatchSemaphore(value: 0)
        hotkey.update(state: .recording)
        hotkey.perform {
            XCTAssertFalse(Thread.isMainThread)
            XCTAssertNil(hotkey.handle(.keyDown, escape))
            done.signal()
        }
        XCTAssertEqual(done.wait(timeout: .now() + 1), .success)
    }
}
