import ObjectiveC
import WebKit
import XCTest
@testable import TossPayments

final class TossPaymentsViewControllerTests: XCTestCase {
    func test_결제_요청_화면이_보낸_error_메시지는_화면을_만든_뒤에_넣은_error_콜백으로_전달된다() throws {
        let service = WidgetService(
            htmlString: "",
            baseURL: URL(string: "https://tosspayments.com")!,
            orderId: "order-1"
        )
        var viewController: TossPaymentsViewController?
        let handlers = RegisteredScriptHandlers.record {
            viewController = TossPaymentsViewController(service: service)
        }
        var fails: [TossPaymentsResult.Fail] = []
        viewController?.error = { fails.append($0) }

        let registered = try XCTUnwrap(handlers[ScriptName.error.rawValue])
        let errorHandler = try XCTUnwrap(
            Mirror(reflecting: registered).children.compactMap { $0.value as? WKScriptMessageHandler }.first
        )
        errorHandler.userContentController(
            WKUserContentController(),
            didReceive: PageMessage(body: [
                "errorCode": "INVALID_ORDER_ID",
                "errorMessage": "주문번호 형식이 맞지 않습니다",
                "orderId": "order-1"
            ])
        )

        XCTAssertEqual(fails.map { $0.errorCode }, ["INVALID_ORDER_ID"])
        XCTAssertEqual(fails.map { $0.errorMessage }, ["주문번호 형식이 맞지 않습니다"])
        XCTAssertEqual(fails.map { $0.orderId }, ["order-1"])
    }
}

private enum RegisteredScriptHandlers {
    static var byName: [String: WKScriptMessageHandler] = [:]

    static func record(while register: () -> Void) -> [String: WKScriptMessageHandler] {
        byName = [:]
        exchangeAdd()
        defer { exchangeAdd() }
        register()
        return byName
    }

    private static func exchangeAdd() {
        guard let original = class_getInstanceMethod(
            WKUserContentController.self,
            #selector(WKUserContentController.add(_:name:))
        ), let recording = class_getInstanceMethod(
            WKUserContentController.self,
            #selector(WKUserContentController.recordingAdd(_:name:))
        ) else { return }
        method_exchangeImplementations(original, recording)
    }
}

private extension WKUserContentController {
    @objc func recordingAdd(_ handler: WKScriptMessageHandler, name: String) {
        RegisteredScriptHandlers.byName[name] = handler
        recordingAdd(handler, name: name)
    }
}

private final class PageMessage: WKScriptMessage {
    private let messageBody: Any

    init(body: Any) {
        messageBody = body
        super.init()
    }

    override var body: Any { messageBody }
}
