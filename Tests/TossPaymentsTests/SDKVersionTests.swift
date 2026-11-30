import XCTest
@testable import TossPayments

final class SDKVersionTests: XCTestCase {
    func test_sdkVersion은_version_파일과_같다() throws {
        let versionFile = URL(fileURLWithPath: #file)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("version")
        let version = try String(contentsOf: versionFile, encoding: .utf8)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        XCTAssertEqual(PaymentWidget.Environment().sdkVersion, version)
    }
}
