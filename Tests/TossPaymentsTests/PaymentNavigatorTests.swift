import WebKit
import XCTest
@testable import TossPayments

final class PaymentNavigatorTests: XCTestCase {
    private var successes: [URL] = []
    private var fails: [URL] = []
    private var navigator: PaymentNavigator!

    override func setUp() {
        super.setUp()
        successes = []
        fails = []
        navigator = PaymentNavigator(
            policy: PaymentNavigationPolicy(resultOrderId: "order-1", baseURL: URL(string: "https://tosspayments.com"))
        )
    }

    func test_메인_프레임의_성공_URL은_이동을_취소하고_성공으로_전달한다() {
        XCTAssertEqual(decide("tosspayments://success?orderId=order-1&amount=1000"), .cancel)
        XCTAssertEqual(successes, [URL(string: "tosspayments://success?orderId=order-1&amount=1000")!])
        XCTAssertEqual(fails, [])
    }

    func test_메인_프레임의_실패_URL은_이동을_취소하고_실패로_전달한다() {
        XCTAssertEqual(decide("tosspayments://fail?code=A&message=B&orderId=order-1"), .cancel)
        XCTAssertEqual(fails, [URL(string: "tosspayments://fail?code=A&message=B&orderId=order-1")!])
        XCTAssertEqual(successes, [])
    }

    func test_서브_프레임이_보낸_성공_URL은_전달하지_않는다() {
        XCTAssertEqual(decide("tosspayments://success?orderId=order-1", sourceIsMainFrame: false), .cancel)
        XCTAssertEqual(successes, [])
        XCTAssertEqual(fails, [])
    }

    func test_대상_프레임이_없는_성공_URL은_전달하지_않는다() {
        XCTAssertEqual(decide("tosspayments://success?orderId=order-1", targetIsMainFrame: nil), .cancel)
        XCTAssertEqual(successes, [])
    }

    func test_orderId가_다른_성공_URL은_전달하지_않고_뒤따르는_올바른_결과는_전달한다() {
        XCTAssertEqual(decide("tosspayments://success?orderId=other"), .cancel)
        XCTAssertEqual(successes, [])
        XCTAssertEqual(decide("tosspayments://success?orderId=order-1"), .cancel)
        XCTAssertEqual(successes.count, 1)
    }

    func test_결과_URL이_두_번_와도_한_번만_전달한다() {
        _ = decide("tosspayments://success?orderId=order-1")
        _ = decide("tosspayments://success?orderId=order-1")
        _ = decide("tosspayments://fail?code=A")
        XCTAssertEqual(successes.count, 1)
        XCTAssertEqual(fails, [])
    }

    func test_실패가_먼저_오면_뒤따르는_성공은_전달하지_않는다() {
        _ = decide("tosspayments://fail?code=A")
        _ = decide("tosspayments://success?orderId=order-1")
        XCTAssertEqual(fails.count, 1)
        XCTAssertEqual(successes, [])
    }

    func test_https는_허용하고_http와_열지_않는_scheme은_취소한다() {
        XCTAssertEqual(decide("https://payment-gateway.tosspayments.com/mobile"), .allow)
        XCTAssertEqual(decide("about:blank", targetIsMainFrame: false), .allow)
        XCTAssertEqual(decide("http://example.com"), .cancel)
        XCTAssertEqual(decide("data:text/html,a"), .cancel)
        XCTAssertEqual(decide("file:///etc/hosts"), .cancel)
        XCTAssertEqual(successes, [])
        XCTAssertEqual(fails, [])
    }

    private func decide(
        _ url: String,
        sourceIsMainFrame: Bool = true,
        targetIsMainFrame: Bool? = true
    ) -> WKNavigationActionPolicy {
        return navigator.actionPolicy(
            for: URL(string: url)!,
            fromMainFrame: sourceIsMainFrame,
            toMainFrame: targetIsMainFrame ?? false,
            onSuccess: { self.successes.append($0) },
            onFail: { self.fails.append($0) }
        )
    }
}
