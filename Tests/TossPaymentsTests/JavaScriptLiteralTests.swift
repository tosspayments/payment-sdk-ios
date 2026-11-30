import JavaScriptCore
import XCTest
@testable import TossPayments

final class JavaScriptLiteralTests: XCTestCase {
    private let trickyValues = [
        "test_ck_abc123",
        "",
        "it's",
        "say \"hi\"",
        "back\\slash",
        "line\nbreak\r\ttab",
        "sep\u{2028}arator\u{2029}",
        "</script>",
        "a');b",
        "a\");b",
        "a\\\");b",
        "${a}`",
        "한글 키 🔑",
        String(repeating: "a'\"\\", count: 25_000)
    ]

    func test_문자열_리터럴은_JS에서_원래_값으로_읽힌다() {
        for value in trickyValues {
            let literal = JavaScriptLiteral.string(value)
            XCTAssertEqual(evaluate("(\(literal))")?.toString(), value)
            XCTAssertTrue(evaluate("typeof (\(literal))")?.toString() == "string")
        }
    }

    func test_문자열_리터럴은_줄_구분_문자를_그대로_두지_않는다() {
        let literal = JavaScriptLiteral.string("a\u{2028}b\u{2029}c\nd")
        XCTAssertFalse(literal.contains("\u{2028}"))
        XCTAssertFalse(literal.contains("\u{2029}"))
        XCTAssertFalse(literal.contains("\n"))
    }

    func test_객체_리터럴은_JS에서_같은_값으로_읽힌다() {
        let message: [String: Any] = [
            "name": "updateAgreementStatus",
            "params": [
                "agreedRequiredTerms": true,
                "terms": [["id": "it's \"1\"\u{2028}", "agreed": false, "required": true]]
            ]
        ]
        guard let literal = JavaScriptLiteral.object(message) else { return XCTFail("직렬화 실패") }
        let context = JSContext()!
        context.evaluateScript("var received = \(literal);")
        XCTAssertNil(context.exception)
        XCTAssertEqual(context.evaluateScript("received.name")?.toString(), "updateAgreementStatus")
        XCTAssertEqual(context.evaluateScript("received.params.agreedRequiredTerms")?.toBool(), true)
        XCTAssertEqual(context.evaluateScript("received.params.terms[0].id")?.toString(), "it's \"1\"\u{2028}")
        XCTAssertEqual(context.evaluateScript("received.params.terms[0].agreed")?.toBool(), false)
    }

    func test_JSON으로_바꿀_수_없는_객체는_리터럴을_만들지_않는다() {
        XCTAssertNil(JavaScriptLiteral.object(["at": Date()]))
        XCTAssertNil(JavaScriptLiteral.object(["value": Double.nan]))
    }

    func test_결제창_요청_스크립트는_clientKey와_결제수단을_문자열로만_넘긴다() {
        for value in trickyValues {
            let service = TossPaymentsService(
                clientKey: value,
                paymentMethod: .custom(method: value),
                paymentInfo: DefaultPaymentInfo(amount: 1000, orderId: "order-1", orderName: value)
            )
            let context = JSContext()!
            context.evaluateScript("""
            var calls = [];
            function TossPayments(key) {
                calls.push(key);
                return {
                    requestPayment: function (method, info) {
                        calls.push(method);
                        calls.push(info.orderName);
                        calls.push(info.successUrl);
                    }
                };
            }
            """)
            context.evaluateScript(service.requestPaymentJavascript)
            XCTAssertNil(context.exception)
            XCTAssertEqual(context.evaluateScript("calls.length")?.toInt32(), 4)
            XCTAssertEqual(context.evaluateScript("calls[0]")?.toString(), value)
            XCTAssertEqual(context.evaluateScript("calls[1]")?.toString(), value)
            XCTAssertEqual(context.evaluateScript("calls[2]")?.toString(), value)
            XCTAssertEqual(context.evaluateScript("calls[3]")?.toString(), "tosspayments://success")
        }
    }

    func test_결제창_요청_스크립트는_정해진_결제수단_이름을_그대로_넘긴다() {
        let service = TossPaymentsService(
            clientKey: "test_ck_abc123",
            paymentMethod: .가상계좌,
            paymentInfo: DefaultPaymentInfo(amount: 1000, orderId: "order-1", orderName: "주문")
        )
        let context = JSContext()!
        context.evaluateScript("""
        var calls = [];
        function TossPayments(key) {
            calls.push(key);
            return { requestPayment: function (method, info) { calls.push(method); calls.push(info.orderId); } };
        }
        """)
        context.evaluateScript(service.requestPaymentJavascript)
        XCTAssertNil(context.exception)
        XCTAssertEqual(context.evaluateScript("calls[0]")?.toString(), "test_ck_abc123")
        XCTAssertEqual(context.evaluateScript("calls[1]")?.toString(), "가상계좌")
        XCTAssertEqual(context.evaluateScript("calls[2]")?.toString(), "order-1")
    }

    @available(*, deprecated)
    func test_위젯_스크립트는_clientKey와_customerKey를_문자열로만_넘긴다() {
        for value in trickyValues {
            let widget = PaymentWidget(clientKey: value, customerKey: value)
            for source in [widget.paymentMethodSource, widget.agreementSource, widget.legacyPaymentMethodSource] {
                let context = JSContext()!
                context.evaluateScript("""
                var calls = [];
                function PaymentWidget(clientKey, customerKey, options) {
                    calls.push(clientKey);
                    calls.push(customerKey);
                    return {
                        renderPaymentMethods: function () { return { updateAmount: function () {} }; },
                        renderAgreement: function () {}
                    };
                }
                """)
                context.evaluateScript(source)
                XCTAssertNil(context.exception)
                XCTAssertEqual(context.evaluateScript("calls.length")?.toInt32(), 2)
                XCTAssertEqual(context.evaluateScript("calls[0]")?.toString(), value)
                XCTAssertEqual(context.evaluateScript("calls[1]")?.toString(), value)
            }
        }
    }

    private func evaluate(_ script: String) -> JSValue? {
        let context = JSContext()!
        let value = context.evaluateScript(script)
        XCTAssertNil(context.exception, script.prefix(80).description)
        return value
    }
}
