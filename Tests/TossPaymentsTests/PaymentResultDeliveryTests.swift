import SwiftUI
import WebKit
import XCTest
@testable import TossPayments

final class PaymentResultDeliveryTests: XCTestCase {
    private let orderId = "order-1"

    func test_결제창은_orderId가_없는_성공_URL을_요청한_orderId의_실패로_한_번_알린다() {
        let receiver = ResultReceiver(service: makeWindowService())
        receiver.navigate("tosspayments://success?paymentType=NORMAL")
        receiver.navigate("tosspayments://success?orderId=")
        assertMissingOrderIdFail(receiver)
    }

    func test_위젯_결제창은_orderId가_없는_성공_URL을_요청한_orderId의_실패로_한_번_알린다() {
        let receiver = ResultReceiver(service: makeWidgetService())
        receiver.navigate("tosspayments://success?paymentType=NORMAL")
        receiver.navigate("tosspayments://success?orderId=")
        assertMissingOrderIdFail(receiver)
    }

    func test_결제창과_위젯_결제창은_다른_orderId의_성공_URL을_알리지_않는다() {
        for service in makeServices() {
            let receiver = ResultReceiver(service: service)
            receiver.navigate("tosspayments://success?orderId=other&paymentKey=key&amount=1000")
            XCTAssertTrue(receiver.spy.successes.isEmpty)
            XCTAssertTrue(receiver.spy.fails.isEmpty)
        }
    }

    func test_결제창과_위젯_결제창은_요청한_orderId의_성공_URL을_성공으로_알린다() {
        for service in makeServices() {
            let receiver = ResultReceiver(service: service)
            receiver.navigate("tosspayments://success?orderId=order-1&paymentKey=key&amount=1000")
            XCTAssertEqual(receiver.spy.successes.map { $0.paymentKey }, ["key"])
            XCTAssertEqual(receiver.spy.successes.map { $0.orderId }, [orderId])
            XCTAssertEqual(receiver.spy.successes.map { $0.amount }, [1000])
            XCTAssertTrue(receiver.spy.fails.isEmpty)
        }
    }

    func test_결제창과_위젯_결제창은_실패를_알린_뒤에_온_성공_URL을_알리지_않는다() {
        for service in makeServices() {
            let receiver = ResultReceiver(service: service)
            receiver.navigate("tosspayments://success?paymentType=NORMAL")
            receiver.navigate("tosspayments://success?orderId=order-1&paymentKey=key&amount=1000")
            XCTAssertEqual(receiver.spy.fails.count, 1)
            XCTAssertTrue(receiver.spy.successes.isEmpty)
        }
    }

    func test_결제창과_위젯_결제창은_성공을_알린_뒤에_온_orderId가_없는_성공_URL을_알리지_않는다() {
        for service in makeServices() {
            let receiver = ResultReceiver(service: service)
            receiver.navigate("tosspayments://success?orderId=order-1&paymentKey=key&amount=1000")
            receiver.navigate("tosspayments://success?paymentType=NORMAL")
            XCTAssertEqual(receiver.spy.successes.count, 1)
            XCTAssertTrue(receiver.spy.fails.isEmpty)
        }
    }

    @available(iOS 14.0, *)
    func test_SwiftUI_결제창은_orderId가_없는_성공_URL을_요청한_orderId의_실패로_한_번_알리고_닫는다() throws {
        let receiver = SwiftUIResultReceiver()
        let view = TossPaymentsView(
            clientKey: "test_ck_abc123",
            paymentMethod: .카드,
            paymentInfo: DefaultPaymentInfo(amount: 1000, orderId: orderId, orderName: "주문"),
            isPresented: receiver.isPresented
        )
        .onSuccess(receiver.handleSuccess)
        .onFail(receiver.handleFail)
        try receiver.navigate(view, "tosspayments://success?paymentType=NORMAL")
        try receiver.navigate(view, "tosspayments://success?orderId=")
        assertMissingOrderIdFail(receiver)
    }

    @available(iOS 14.0, *)
    @available(*, deprecated)
    func test_SwiftUI_PaymentWidgetView는_orderId가_없는_성공_URL을_요청한_orderId의_실패로_한_번_알리고_닫는다() throws {
        let receiver = SwiftUIResultReceiver()
        let view = PaymentWidgetView(
            clientKey: "test_ck_abc123",
            paymentMethod: .카드,
            paymentInfo: DefaultPaymentInfo(amount: 1000, orderId: orderId, orderName: "주문"),
            isPresented: receiver.isPresented
        )
        .onSuccess(receiver.handleSuccess)
        .onFail(receiver.handleFail)
        try receiver.navigate(view, "tosspayments://success?paymentType=NORMAL")
        try receiver.navigate(view, "tosspayments://success?orderId=")
        assertMissingOrderIdFail(receiver)
    }

    @available(iOS 14.0, *)
    private func assertMissingOrderIdFail(
        _ receiver: SwiftUIResultReceiver,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(receiver.policies, [.cancel, .cancel], file: file, line: line)
        XCTAssertEqual(receiver.fails.map { $0.errorCode }, ["INVALID_PAYMENT_RESULT"], file: file, line: line)
        XCTAssertEqual(receiver.fails.map { $0.errorMessage }, ["결제 결과에 주문번호가 없습니다"], file: file, line: line)
        XCTAssertEqual(receiver.fails.map { $0.orderId }, [orderId], file: file, line: line)
        XCTAssertEqual(receiver.successCount, 0, file: file, line: line)
        XCTAssertEqual(receiver.presentedValues, [false], file: file, line: line)
    }

    private func assertMissingOrderIdFail(
        _ receiver: ResultReceiver,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(receiver.policies, [.cancel, .cancel], file: file, line: line)
        XCTAssertEqual(receiver.spy.fails.map { $0.errorCode }, ["INVALID_PAYMENT_RESULT"], file: file, line: line)
        XCTAssertEqual(
            receiver.spy.fails.map { $0.errorMessage },
            ["결제 결과에 주문번호가 없습니다"],
            file: file,
            line: line
        )
        XCTAssertEqual(receiver.spy.fails.map { $0.orderId }, [orderId], file: file, line: line)
        XCTAssertTrue(receiver.spy.successes.isEmpty, file: file, line: line)
    }

    private func makeServices() -> [PaymentServiceProtocol] {
        return [makeWindowService(), makeWidgetService()]
    }

    private func makeWindowService() -> PaymentServiceProtocol {
        return TossPaymentsService(
            clientKey: "test_ck_abc123",
            paymentMethod: .카드,
            paymentInfo: DefaultPaymentInfo(amount: 1000, orderId: orderId, orderName: "주문")
        )
    }

    private func makeWidgetService() -> PaymentServiceProtocol {
        return WidgetService(htmlString: "", baseURL: URL(string: "https://tosspayments.com")!, orderId: orderId)
    }
}

private final class ResultReceiver: HandleURLResult {
    let spy = DelegateSpy()
    private(set) var policies: [WKNavigationActionPolicy] = []
    private let service: PaymentServiceProtocol
    private let webView = WKWebView()

    var delegate: TossPaymentsDelegate? { spy }

    init(service: PaymentServiceProtocol) {
        self.service = service
        service.successURLHandler = { [weak self] in self?.handleSuccessURL($0) }
        service.failURLHandler = { [weak self] in self?.handleFailURL($0) }
    }

    func navigate(_ url: String) {
        let action = MainFrameNavigationAction(url: URL(string: url)!)
        service.webView?(webView, decidePolicyFor: action) { self.policies.append($0) }
    }
}

@available(iOS 14.0, *)
private final class SwiftUIResultReceiver {
    private(set) var policies: [WKNavigationActionPolicy] = []
    private(set) var fails: [TossPaymentsResult.Fail] = []
    private(set) var successCount = 0
    private(set) var presentedValues: [Bool] = []
    private let webView = WKWebView()

    var isPresented: Binding<Bool> {
        Binding(get: { true }, set: { self.presentedValues.append($0) })
    }

    func handleSuccess(paymentKey: String, orderId: String, amount: Int64) {
        successCount += 1
    }

    func handleFail(errorCode: String, errorMessage: String, orderId: String) {
        fails.append(TossPaymentsResult.Fail(errorCode: errorCode, errorMessage: errorMessage, orderId: orderId))
    }

    func navigate<Content: View>(_ view: Content, _ url: String) throws {
        let service = try XCTUnwrap(
            Mirror(reflecting: view).children.compactMap { $0.value as? TossPaymentsService }.first
        )
        let action = MainFrameNavigationAction(url: URL(string: url)!)
        service.webView(webView, decidePolicyFor: action) { self.policies.append($0) }
    }
}

private final class DelegateSpy: TossPaymentsDelegate {
    private(set) var successes: [TossPaymentsResult.Success] = []
    private(set) var fails: [TossPaymentsResult.Fail] = []

    func handleSuccessResult(_ success: TossPaymentsResult.Success) {
        successes.append(success)
    }

    func handleFailResult(_ fail: TossPaymentsResult.Fail) {
        fails.append(fail)
    }
}

private final class MainFrameNavigationAction: WKNavigationAction {
    private static let mainFrame = MainFrameInfo()
    private let navigationRequest: URLRequest

    init(url: URL) {
        navigationRequest = URLRequest(url: url)
        super.init()
    }

    override var request: URLRequest { navigationRequest }
    override var targetFrame: WKFrameInfo? { MainFrameNavigationAction.mainFrame }
}

private final class MainFrameInfo: WKFrameInfo {
    override var isMainFrame: Bool { true }
}
