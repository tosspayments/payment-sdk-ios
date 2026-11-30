import XCTest
@testable import TossPayments

final class TossPaymentsEnvironmentTests: XCTestCase {
    override func tearDown() {
        TossPaymentsEnvironment.stage = "v1"
        super.tearDown()
    }

    func test_기본_stage는_v1이다() {
        XCTAssertEqual(TossPaymentsEnvironment.stage, "v1")
        XCTAssertEqual(TossPaymentsEnvironment.scriptStage, "v1")
    }

    func test_정해진_stage는_그대로_쓴다() {
        for stage in ["v1", "beta", "alpha"] {
            TossPaymentsEnvironment.stage = stage
            XCTAssertEqual(TossPaymentsEnvironment.scriptStage, stage)
        }
    }

    func test_정해지지_않은_stage는_v1으로_바꿔_쓴다() {
        let stages = [
            "", " ", "V1", "v2", "v1 ", " beta", "v1/../x", "v1/payment", "alpha?x=1", "beta#a",
            "v1\"></script><script>alert(1)</script>", "../v1", "//example.com", "live", "staging"
        ]
        for stage in stages {
            TossPaymentsEnvironment.stage = stage
            XCTAssertEqual(TossPaymentsEnvironment.scriptStage, "v1", stage)
        }
    }

    func test_공개_변수는_넣은_값을_그대로_돌려준다() {
        TossPaymentsEnvironment.stage = "custom"
        XCTAssertEqual(TossPaymentsEnvironment.stage, "custom")
    }

    func test_결제창과_위젯_HTML은_정해진_stage의_스크립트만_불러온다() {
        let service = TossPaymentsService(
            clientKey: "test_ck_abc123",
            paymentMethod: .카드,
            paymentInfo: DefaultPaymentInfo(amount: 1000, orderId: "order-1", orderName: "주문")
        )
        let widget = PaymentWidget(clientKey: "test_ck_abc123", customerKey: "customer")

        TossPaymentsEnvironment.stage = "beta"
        XCTAssertTrue(service.htmlString.contains("<script src=\"https://js.tosspayments.com/beta\"></script>"))
        XCTAssertTrue(widget.htmlString.contains("<script src=\"https://js.tosspayments.com/beta/payment-widget\"></script>"))

        TossPaymentsEnvironment.stage = "x\"></script><script src=\"https://example.com/a.js"
        XCTAssertTrue(service.htmlString.contains("<script src=\"https://js.tosspayments.com/v1\"></script>"))
        XCTAssertTrue(widget.htmlString.contains("<script src=\"https://js.tosspayments.com/v1/payment-widget\"></script>"))
        XCTAssertFalse(service.htmlString.contains("example.com"))
        XCTAssertFalse(widget.htmlString.contains("example.com"))
    }
}
