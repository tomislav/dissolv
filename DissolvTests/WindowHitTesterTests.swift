import XCTest
@testable import Dissolv

final class WindowHitTesterTests: XCTestCase {
    private func window(pid: Int, layer: Int = 0, frame: CGRect) -> [String: Any] {
        [
            kCGWindowOwnerPID as String: pid,
            kCGWindowLayer as String: layer,
            kCGWindowBounds as String: frame.dictionaryRepresentation as NSDictionary,
        ]
    }

    func testReturnsFrontmostWindowContainingPoint() {
        let windows = [
            window(pid: 1, frame: CGRect(x: 0, y: 0, width: 100, height: 100)),
            window(pid: 2, frame: CGRect(x: 0, y: 0, width: 500, height: 500)),
        ]

        XCTAssertEqual(WindowHitTester.owningProcess(at: CGPoint(x: 50, y: 50), in: windows), 1)
        XCTAssertEqual(WindowHitTester.owningProcess(at: CGPoint(x: 300, y: 300), in: windows), 2)
    }

    func testSkipsNonNormalLayers() {
        let windows = [
            window(pid: 1, layer: 25, frame: CGRect(x: 0, y: 0, width: 1000, height: 30)),
            window(pid: 2, frame: CGRect(x: 0, y: 0, width: 500, height: 500)),
        ]

        XCTAssertEqual(WindowHitTester.owningProcess(at: CGPoint(x: 10, y: 10), in: windows), 2)
    }

    func testReturnsNilWhenNoWindowContainsPoint() {
        let windows = [window(pid: 1, frame: CGRect(x: 0, y: 0, width: 100, height: 100))]

        XCTAssertNil(WindowHitTester.owningProcess(at: CGPoint(x: 200, y: 200), in: windows))
    }
}
