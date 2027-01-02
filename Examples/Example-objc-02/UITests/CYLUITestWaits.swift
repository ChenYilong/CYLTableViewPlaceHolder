import XCTest

/// The waits the objc-02 UI tests share: wait for a state, then for an element's top edge to settle.
extension XCTestCase {
    /// Waits until `state` holds, for at most `timeout` seconds (XCTest's clock); returns whether it did.
    @discardableResult
    @MainActor
    func waitForState(timeout: TimeInterval = 10, _ state: @escaping () -> Bool) -> Bool {
        let expectation = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in state() }, object: nil)
        return XCTWaiter.wait(for: [expectation], timeout: timeout) == .completed
    }

    /// Waits until the element's top edge stops moving: the same value on three reads in a row.
    @MainActor
    func waitUntilSettled(_ element: XCUIElement, timeout: TimeInterval = 10) {
        var last: CGFloat?
        var sameReads = 0
        waitForState(timeout: timeout) {
            let minY = element.frame.minY
            sameReads = minY == last ? sameReads + 1 : 0
            last = minY
            return sameReads >= 2
        }
    }
}
