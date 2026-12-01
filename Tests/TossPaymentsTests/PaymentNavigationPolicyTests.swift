import XCTest
@testable import TossPayments

final class PaymentNavigationPolicyTests: XCTestCase {
    private let orderId = "order-20261130"
    private lazy var policy = PaymentNavigationPolicy(
        resultOrderId: orderId,
        baseURL: URL(string: "https://tosspayments.com")
    )
    private let withoutResult = PaymentNavigationPolicy(resultOrderId: nil, baseURL: nil)

    func test_요청한_orderId의_성공_URL은_성공으로_받는다() {
        let url = "tosspayments://success?paymentType=NORMAL&orderId=order-20261130&paymentKey=key&amount=1000"
        XCTAssertEqual(decide(url), .success(URL(string: url)!))
    }

    func test_실패_URL은_실패로_받는다() {
        let url = "tosspayments://fail?code=PAY_PROCESS_CANCELED&message=canceled&orderId=order-20261130"
        XCTAssertEqual(decide(url), .fail(URL(string: url)!))
    }

    func test_실패_URL은_orderId가_없거나_달라도_실패로_받는다() {
        for url in ["tosspayments://fail?code=A&message=B", "tosspayments://fail?orderId=other"] {
            XCTAssertEqual(decide(url), .fail(URL(string: url)!), url)
        }
    }

    func test_orderId가_요청과_다른_성공_URL은_받지_않는다() {
        XCTAssertEqual(decide("tosspayments://success?orderId=other&paymentKey=key&amount=1000"), .cancel)
        XCTAssertEqual(decide("tosspayments://success?orderId=order-20261130x&paymentKey=key&amount=1000"), .cancel)
        XCTAssertEqual(decide("tosspayments://success?orderId=ORDER-20261130&paymentKey=key&amount=1000"), .cancel)
    }

    func test_orderId가_없거나_빈_성공_URL은_요청한_orderId의_실패로_받는다() {
        let urls = [
            "tosspayments://success",
            "tosspayments://success?paymentType=NORMAL",
            "tosspayments://success?paymentKey=key&amount=1000",
            "tosspayments://success?orderId=&paymentKey=key",
            "tosspayments://success?orderId",
            "tosspayments://success?orderId=&orderId="
        ]
        for url in urls {
            guard case .fail(let failURL) = decide(url) else {
                XCTFail(url)
                continue
            }
            XCTAssertEqual(failURL.scheme, "tosspayments", url)
            XCTAssertEqual(failURL.host, "fail", url)
            XCTAssertEqual(query(of: failURL, "code"), "INVALID_PAYMENT_RESULT", url)
            XCTAssertEqual(query(of: failURL, "message"), "결제 결과에 주문번호가 없습니다", url)
            XCTAssertEqual(query(of: failURL, "orderId"), orderId, url)
        }
    }

    func test_orderId가_없는_성공_URL의_실패에는_요청한_orderId가_글자_그대로_담긴다() {
        for requested in ["a=b&c d", "주문-1", "a%3Db", "A_b-1="] {
            let policy = PaymentNavigationPolicy(resultOrderId: requested, baseURL: nil)
            guard case .fail(let failURL) = policy.decision(
                for: URL(string: "tosspayments://success?paymentType=NORMAL")!,
                toMainFrame: true
            ) else {
                XCTFail(requested)
                continue
            }
            XCTAssertEqual(query(of: failURL, "orderId"), requested)
        }
    }

    func test_빈_orderId와_다른_orderId가_함께_오는_성공_URL은_받지_않는다() {
        XCTAssertEqual(decide("tosspayments://success?orderId=&orderId=other"), .cancel)
        XCTAssertEqual(decide("tosspayments://success?orderId=&orderId=order-20261130"), .cancel)
    }

    func test_orderId가_없는_성공_URL도_메인_프레임으로_가지_않으면_받지_않는다() {
        XCTAssertEqual(decide("tosspayments://success?paymentType=NORMAL", toMainFrame: false), .cancel)
    }

    func test_결과를_받지_않는_WebView는_orderId가_없는_성공_URL도_취소한다() {
        let url = URL(string: "tosspayments://success?paymentType=NORMAL")!
        XCTAssertEqual(withoutResult.decision(for: url, toMainFrame: true), .cancel)
    }

    func test_orderId가_여러_번_나오는_성공_URL은_받지_않는다() {
        XCTAssertEqual(decide("tosspayments://success?orderId=order-20261130&orderId=other"), .cancel)
        XCTAssertEqual(decide("tosspayments://success?orderId=other&orderId=order-20261130"), .cancel)
        XCTAssertEqual(decide("tosspayments://success?orderId=order-20261130&orderId=order-20261130"), .cancel)
    }

    func test_orderId에_쓸_수_있는_문자는_모두_그대로_비교한다() {
        let orderIds = [
            "abcdefghijklmnopqrstuvwxyz", "ABCDEFGHIJKLMNOPQRSTUVWXYZ", "0123456789", "a-b_c=d", "==a==", "-_=-_=",
            "F59C831D-CA54-495A-8E88-69C6594E89EF", "aB3-_=", String(repeating: "a1-_=", count: 12) + "abcd"
        ]
        for orderId in orderIds {
            let policy = PaymentNavigationPolicy(resultOrderId: orderId, baseURL: nil)
            let query = "paymentType=NORMAL&orderId=\(orderId)&paymentKey=key&amount=1000"
            let url = URL(string: "tosspayments://success?\(query)")!
            XCTAssertEqual(policy.decision(for: url, toMainFrame: true), .success(url), orderId)
        }
    }

    func test_orderId가_퍼센트_인코딩되어_와도_같은_값이면_성공으로_받는다() {
        let cases = [
            ("a-b_c=d", "a-b_c%3Dd"),
            ("a-b_c=d", "a%2Db%5Fc%3Dd"),
            ("a=b@c.d", "a%3Db%40c.d"),
            ("주문=1", "%EC%A3%BC%EB%AC%B8%3D1"),
            ("order 1", "order%201")
        ]
        for (orderId, encoded) in cases {
            let policy = PaymentNavigationPolicy(resultOrderId: orderId, baseURL: nil)
            let url = URL(string: "tosspayments://success?orderId=\(encoded)&amount=1")!
            XCTAssertEqual(policy.decision(for: url, toMainFrame: true), .success(url), encoded)
        }
    }

    func test_요청_orderId가_퍼센트_인코딩된_값이어도_같은_주문이면_성공으로_받는다() {
        let policy = PaymentNavigationPolicy(resultOrderId: "a%3Db", baseURL: nil)
        let decoded = URL(string: "tosspayments://success?orderId=a%3Db")!
        let literal = URL(string: "tosspayments://success?orderId=a%253Db")!
        XCTAssertEqual(policy.decision(for: decoded, toMainFrame: true), .success(decoded))
        XCTAssertEqual(policy.decision(for: literal, toMainFrame: true), .success(literal))
    }

    func test_쿼리_순서가_달라도_orderId가_같으면_성공으로_받는다() {
        let urls = [
            "tosspayments://success?orderId=order-20261130&paymentKey=key&amount=1000",
            "tosspayments://success?amount=1000&paymentKey=key&orderId=order-20261130",
            "tosspayments://success?paymentKey=key&orderId=order-20261130&amount=1000&paymentType=BRANDPAY",
            "tosspayments://success/?orderId=order-20261130",
            "tosspayments://success?orderId=order-20261130#fragment"
        ]
        for url in urls {
            XCTAssertEqual(decide(url), .success(URL(string: url)!), url)
        }
    }

    func test_host가_접두어만_같은_URL은_결과로_받지_않는다() {
        XCTAssertEqual(decide("tosspayments://successful?orderId=order-20261130"), .cancel)
        XCTAssertEqual(decide("tosspayments://success.example.com?orderId=order-20261130"), .cancel)
        XCTAssertEqual(decide("tosspayments://failure?orderId=order-20261130"), .cancel)
        XCTAssertEqual(decide("tosspayments://fail.example.com"), .cancel)
        XCTAssertEqual(decide("tosspayments://other"), .cancel)
    }

    func test_scheme이_접두어만_같은_URL은_결과가_아니다() {
        let url = "tosspaymentsx://success?orderId=order-20261130"
        XCTAssertEqual(decide(url), .openExternally(URL(string: url)!))
    }

    func test_scheme과_host는_대소문자를_가리지_않는다() {
        let url = "TOSSPAYMENTS://SUCCESS?orderId=order-20261130"
        XCTAssertEqual(decide(url), .success(URL(string: url)!))
        XCTAssertEqual(decide("TossPayments://Fail"), .fail(URL(string: "TossPayments://Fail")!))
    }

    func test_host가_없는_결과_scheme_URL은_받지_않는다() {
        XCTAssertEqual(decide("tosspayments:success?orderId=order-20261130"), .cancel)
        XCTAssertEqual(decide("tosspayments:///success?orderId=order-20261130"), .cancel)
        XCTAssertEqual(decide("tosspayments://"), .cancel)
    }

    func test_서브_프레임이나_새_창으로_가는_결과_URL은_받지_않는다() {
        let success = URL(string: "tosspayments://success?orderId=order-20261130")!
        let fail = URL(string: "tosspayments://fail?code=A")!
        XCTAssertEqual(policy.decision(for: success, toMainFrame: false), .cancel)
        XCTAssertEqual(policy.decision(for: fail, toMainFrame: false), .cancel)
    }

    func test_결과를_받지_않는_WebView는_결과_URL을_취소한다() {
        let success = URL(string: "tosspayments://success?orderId=order-20261130")!
        let fail = URL(string: "tosspayments://fail?code=A")!
        XCTAssertEqual(withoutResult.decision(for: success, toMainFrame: true), .cancel)
        XCTAssertEqual(withoutResult.decision(for: fail, toMainFrame: true), .cancel)
    }

    func test_요청_orderId가_비어_있으면_성공으로_받는_URL은_없고_실패_URL은_받는다() {
        let policy = PaymentNavigationPolicy(resultOrderId: "", baseURL: nil)
        let fail = URL(string: "tosspayments://fail?code=A&message=B")!
        for url in ["tosspayments://success?orderId=", "tosspayments://success"] {
            guard case .fail(let failURL) = policy.decision(for: URL(string: url)!, toMainFrame: true) else {
                XCTFail(url)
                continue
            }
            XCTAssertEqual(query(of: failURL, "code"), "INVALID_PAYMENT_RESULT", url)
            XCTAssertEqual(query(of: failURL, "orderId"), "", url)
        }
        let other = URL(string: "tosspayments://success?orderId=other")!
        XCTAssertEqual(policy.decision(for: other, toMainFrame: true), .cancel)
        XCTAssertEqual(policy.decision(for: fail, toMainFrame: true), .fail(fail))
    }

    func test_https와_about은_어느_프레임에서나_허용한다() {
        let urls = [
            "https://payment-gateway.tosspayments.com/mobile",
            "HTTPS://card.example.com/auth",
            "about:blank",
            "about:srcdoc"
        ]
        for url in urls {
            XCTAssertEqual(decide(url), .allow, url)
            XCTAssertEqual(policy.decision(for: URL(string: url)!, toMainFrame: false), .allow, url)
            XCTAssertEqual(withoutResult.decision(for: URL(string: url)!, toMainFrame: true), .allow, url)
        }
    }

    func test_http_이동은_취소한다() {
        XCTAssertEqual(decide("http://tosspayments.com/"), .cancel)
        XCTAssertEqual(decide("HTTP://card.example.com/banner"), .cancel)
        XCTAssertEqual(withoutResult.decision(for: URL(string: "http://example.com")!, toMainFrame: true), .cancel)
        XCTAssertEqual(policy.decision(for: URL(string: "http://example.com")!, toMainFrame: false), .cancel)
    }

    func test_baseURL이_http이면_같은_출처의_http만_허용한다() {
        let baseURL = URL(string: "http://localhost:3000/callback")
        let policy = PaymentNavigationPolicy(resultOrderId: orderId, baseURL: baseURL)
        func decide(_ url: String) -> PaymentNavigationDecision {
            return policy.decision(for: URL(string: url)!, toMainFrame: true)
        }
        XCTAssertEqual(decide("http://localhost:3000/callback?code=1"), .allow)
        XCTAssertEqual(decide("http://LOCALHOST:3000/other"), .allow)
        XCTAssertEqual(decide("http://localhost/callback"), .cancel)
        XCTAssertEqual(decide("http://localhost:3001/callback"), .cancel)
        XCTAssertEqual(decide("http://localhost.example.com:3000/callback"), .cancel)
        XCTAssertEqual(decide("http://example.com/"), .cancel)
        XCTAssertEqual(decide("https://localhost:3000/callback"), .allow)
    }

    func test_열지_않는_scheme은_취소한다() {
        let urls = [
            "javascript:void(0)", "JAVASCRIPT:void(0)", "file:///tmp/a.html", "File:///tmp/a.html",
            "content://com.example/file", "data:text/plain,a", "DATA:text/plain,a"
        ]
        for url in urls {
            XCTAssertEqual(decide(url), .cancel, url)
            XCTAssertEqual(withoutResult.decision(for: URL(string: url)!, toMainFrame: false), .cancel, url)
        }
    }

    func test_카드사와_간편결제_앱_scheme은_모두_외부로_연다() {
        for app in AppSchemeManager.allCases {
            let url = URL(string: "\(app.scheme)://pay?token=1")!
            XCTAssertEqual(policy.decision(for: url, toMainFrame: true), .openExternally(url), app.scheme)
            XCTAssertEqual(withoutResult.decision(for: url, toMainFrame: true), .openExternally(url), app.scheme)
        }
    }

    func test_목록에_없는_scheme도_외부로_연다() {
        let urls = [
            "newbankapp://pay", "tel:15447772", "mailto:support@example.com", "sms:1234",
            "itms-apps://itunes.apple.com/app/id839333328", "httpx://example.com", "liivbank://pay"
        ]
        for url in urls {
            XCTAssertEqual(decide(url), .openExternally(URL(string: url)!), url)
        }
    }

    func test_서브_프레임의_앱_scheme도_외부로_연다() {
        let url = URL(string: "ispmobile://TID=1")!
        XCTAssertEqual(policy.decision(for: url, toMainFrame: false), .openExternally(url))
    }

    func test_URL이_없으면_허용한다() {
        XCTAssertEqual(policy.decision(for: nil, toMainFrame: true), .allow)
    }

    private func decide(_ url: String, toMainFrame: Bool = true) -> PaymentNavigationDecision {
        return policy.decision(for: URL(string: url)!, toMainFrame: toMainFrame)
    }

    private func query(of url: URL, _ name: String) -> String? {
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        return items.first { $0.name == name }?.value
    }
}
