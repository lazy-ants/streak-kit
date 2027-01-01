// No @testable: this file sees what an app sees.
import StreakKit
import XCTest

final class PublicAPITests: XCTestCase {
    func testAnAppCanBuildAResult() {
        let result = StreakResult(current: 3, longest: 5, atRisk: true)
        XCTAssertEqual([result.current, result.longest], [3, 5])
        XCTAssertTrue(result.atRisk)
        XCTAssertFalse(StreakResult(current: 1, longest: 1).atRisk)
    }

    func testAResultCanCrossConcurrencyDomains() {
        func requireSendable<T: Sendable>(_: T.Type) {}
        requireSendable(StreakResult.self)
    }
}
