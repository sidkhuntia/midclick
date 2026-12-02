import XCTest
@testable import MidClickKit

final class TapDetectorTests: XCTestCase {
    private func fingers(_ n: Int, dx: Float = 0) -> [Touch] {
        (0..<n).map { Touch(id: Int32($0), x: 0.3 + Float($0) * 0.1 + dx, y: 0.5) }
    }

    func testQuickThreeFingerTapFires() {
        var d = TapDetector()
        XCTAssertNil(d.feed(fingers(1), at: 0.00))
        XCTAssertNil(d.feed(fingers(2), at: 0.02))
        XCTAssertNil(d.feed(fingers(3), at: 0.04))
        XCTAssertNil(d.feed(fingers(3), at: 0.10))
        let tap = d.feed([], at: 0.15)
        XCTAssertNotNil(tap)
        XCTAssertEqual(tap!.x, 0.4, accuracy: 0.001)
    }

    func testSlowPressDoesNotFire() {
        var d = TapDetector()
        _ = d.feed(fingers(3), at: 0)
        _ = d.feed(fingers(3), at: 0.2)
        XCTAssertNil(d.feed([], at: 0.6))
    }

    func testSwipeDoesNotFire() {
        var d = TapDetector()
        _ = d.feed(fingers(3), at: 0)
        _ = d.feed(fingers(3, dx: 0.1), at: 0.1)
        XCTAssertNil(d.feed([], at: 0.15))
    }

    func testFourFingersCancels() {
        var d = TapDetector()
        _ = d.feed(fingers(3), at: 0)
        _ = d.feed(fingers(4), at: 0.05)
        _ = d.feed(fingers(3), at: 0.08)
        XCTAssertNil(d.feed([], at: 0.12))
    }

    func testTwoFingerTapDoesNotFire() {
        var d = TapDetector()
        _ = d.feed(fingers(2), at: 0)
        XCTAssertNil(d.feed([], at: 0.1))
    }

    func testStaggeredLandingDoesNotFire() {
        var d = TapDetector()
        _ = d.feed(fingers(1), at: 0)
        _ = d.feed(fingers(2), at: 0.1)
        _ = d.feed(fingers(3), at: 0.2)
        XCTAssertNil(d.feed([], at: 0.25))
    }

    func testDetectorResetsBetweenTaps() {
        var d = TapDetector()
        _ = d.feed(fingers(3), at: 0)
        XCTAssertNotNil(d.feed([], at: 0.1))
        _ = d.feed(fingers(3), at: 1.0)
        XCTAssertNotNil(d.feed([], at: 1.1))
    }
}

final class ShortcutTests: XCTestCase {
    func testDefaultShortcutReadsNaturally() {
        XCTAssertEqual(Shortcut.default.display, "⇧⌘M")
    }

    func testSettingsRoundTrip() {
        let defaults = UserDefaults(suiteName: "midclick-test-\(UUID().uuidString)")!
        let s = Settings(defaults: defaults)
        XCTAssertEqual(s.modifierClick, .option)
        s.modifierClick = .control
        s.shortcut = Shortcut(keyCode: 9, carbonModifiers: Shortcut.cmd | Shortcut.option)
        let again = Settings(defaults: defaults)
        XCTAssertEqual(again.modifierClick, .control)
        XCTAssertEqual(again.shortcut.display, "⌥⌘V")
    }
}
