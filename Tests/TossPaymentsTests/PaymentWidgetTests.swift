import WebKit
import XCTest
@testable import TossPayments

final class PaymentWidgetTests: XCTestCase {
    func test_약관_위젯의_error_메시지는_약관_위젯_delegate로_전달된다() throws {
        let widget = makeWidget()
        let paymentMethods = widget.renderPaymentMethods(amount: PaymentMethodWidget.Amount(value: 1000))
        let (agreement, errorHandler) = try renderAgreement(widget)
        let paymentMethodsSpy = WidgetStatusSpy()
        let agreementSpy = WidgetStatusSpy()
        paymentMethods.widgetStatusDelegate = paymentMethodsSpy
        agreement.widgetStatusDelegate = agreementSpy

        send(errorMessage, to: errorHandler)

        assertReceivedAgreementFail(agreementSpy)
        XCTAssertTrue(paymentMethodsSpy.fails.isEmpty)
    }

    func test_약관_위젯_delegate가_없으면_약관_위젯의_error_메시지는_결제수단_위젯_delegate로_전달된다() throws {
        let widget = makeWidget()
        let paymentMethods = widget.renderPaymentMethods(amount: PaymentMethodWidget.Amount(value: 1000))
        let (agreement, errorHandler) = try renderAgreement(widget)
        let paymentMethodsSpy = WidgetStatusSpy()
        paymentMethods.widgetStatusDelegate = paymentMethodsSpy

        send(errorMessage, to: errorHandler)

        XCTAssertNil(agreement.widgetStatusDelegate)
        assertReceivedAgreementFail(paymentMethodsSpy)
    }

    func test_결제수단_위젯은_https_이동을_허용하고_http와_javascript_이동을_취소한다() throws {
        let paymentMethods = makeWidget().renderPaymentMethods(amount: PaymentMethodWidget.Amount(value: 1000))
        try assertAllowsOnlyHTTPSNavigation(paymentMethods)
    }

    func test_약관_위젯은_https_이동을_허용하고_http와_javascript_이동을_취소한다() throws {
        let agreement = makeWidget().renderAgreement()
        try assertAllowsOnlyHTTPSNavigation(agreement)
    }

    private let errorMessage = [
        "errorCode": "INVALID_VARIANT_KEY",
        "errorMessage": "약관 위젯을 불러오지 못했습니다",
        "orderId": "order-1"
    ]

    private func makeWidget() -> PaymentWidget {
        return PaymentWidget(clientKey: "test_ck_abc123", customerKey: "customer-1")
    }

    private func renderAgreement(_ widget: PaymentWidget) throws -> (AgreementWidget, WKScriptMessageHandler) {
        var agreement: AgreementWidget?
        let handlers = RegisteredScriptHandlers.record {
            agreement = widget.renderAgreement()
        }
        let registered = try XCTUnwrap(handlers[ScriptName.error.rawValue])
        let errorHandler = try XCTUnwrap(
            Mirror(reflecting: registered).children.compactMap { $0.value as? WKScriptMessageHandler }.first
        )
        return (try XCTUnwrap(agreement), errorHandler)
    }

    private func send(_ body: [String: String], to handler: WKScriptMessageHandler) {
        handler.userContentController(WKUserContentController(), didReceive: PageMessage(body: body))
    }

    private func assertReceivedAgreementFail(
        _ spy: WidgetStatusSpy,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(spy.fails.map { $0.name }, ["agreement"], file: file, line: line)
        XCTAssertEqual(spy.fails.map { $0.fail.errorCode }, ["INVALID_VARIANT_KEY"], file: file, line: line)
        XCTAssertEqual(
            spy.fails.map { $0.fail.errorMessage },
            ["약관 위젯을 불러오지 못했습니다"],
            file: file,
            line: line
        )
        XCTAssertEqual(spy.fails.map { $0.fail.orderId }, ["order-1"], file: file, line: line)
    }

    private func assertAllowsOnlyHTTPSNavigation(
        _ webView: WKWebView,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws {
        let delegate = try XCTUnwrap(webView.navigationDelegate, file: file, line: line)
        var policies: [WKNavigationActionPolicy] = []
        for url in ["https://payment-gateway.tosspayments.com/mobile", "http://example.com", "javascript:void(0)"] {
            let action = MainFrameNavigationAction(url: URL(string: url)!)
            delegate.webView?(webView, decidePolicyFor: action) { policies.append($0) }
        }
        XCTAssertEqual(policies, [.allow, .cancel, .cancel], file: file, line: line)
    }
}

private final class WidgetStatusSpy: TossPaymentsWidgetStatusDelegate {
    private(set) var fails: [(name: String, fail: TossPaymentsResult.Fail)] = []

    func didReceiveFail(_ name: String, fail: TossPaymentsResult.Fail) {
        fails.append((name, fail))
    }
}
