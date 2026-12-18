@testable import IONCameraLib
import XCTest

class IONCAMRFlowResultsDelegateMock: IONCAMRFlowResultsDelegate {
    var resultArray: [IONCAMRMediaResult]?
    var resultSingle: IONCAMRMediaResult?
    var error: IONCAMRError?
    var wasCancelled = false

    /// Fulfilled when the flow reports its outcome, possibly from another thread. Unlike a continuation, it can't miss an outcome that is
    /// reported before or while the test starts waiting.
    private let outcomeReported: XCTestExpectation = {
        let expectation = XCTestExpectation(description: "The flow reports its outcome")
        expectation.assertForOverFulfill = false
        return expectation
    }()

    func didReturn(_ result: Result<Encodable, IONCAMRError>) {
        switch result {
        case .success(let value):
            resultArray = value as? [IONCAMRMediaResult]
            resultSingle = value as? IONCAMRMediaResult
        case .failure(let error):
            self.error = error
        }
        outcomeReported.fulfill()
    }

    func didCancel(_ error: IONCAMRError) {
        wasCancelled = true
        outcomeReported.fulfill()
    }

    /// Waits for the flow to report its outcome, failing the test instead of hanging when it doesn't.
    func waitForResult(timeout: TimeInterval = 10, file: StaticString = #filePath, line: UInt = #line) async {
        let result = await XCTWaiter().fulfillment(of: [outcomeReported], timeout: timeout)
        if result != .completed {
            XCTFail("The flow didn't report its outcome within \(timeout) seconds", file: file, line: line)
        }
    }
}
