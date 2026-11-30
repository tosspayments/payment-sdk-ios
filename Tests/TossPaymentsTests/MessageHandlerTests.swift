import JavaScriptCore
import ObjectiveC
import WebKit
import XCTest
@testable import TossPayments

final class MessageHandlerTests: XCTestCase {
    func test_updateAgreementStatus_메시지는_결제수단_위젯에서_같은_값으로_읽히는_스크립트로_전달된다() throws {
        let paymentMethods = PaymentMethodWidget(baseURL: URL(string: "https://tosspayments.com")!)
        let handler = MessageHandler(paymentMethod: paymentMethods, agreement: nil)
        let termId = "it's \"1\" back\\slash\nline\u{2028}separator"

        let scripts = EvaluatedScripts.record {
            handler.handle(jsonObject: [
                "name": "updateAgreementStatus",
                "params": [
                    "agreedRequiredTerms": true,
                    "terms": [["id": termId, "agreed": false, "required": true]]
                ]
            ])
        }

        XCTAssertEqual(scripts.count, 1)
        let context = try XCTUnwrap(JSContext())
        context.evaluateScript("""
        var received;
        var widget = { updateAgreementStatus: function (message) { received = message; } };
        """)
        context.evaluateScript(try XCTUnwrap(scripts.first))
        XCTAssertNil(context.exception)
        XCTAssertEqual(context.evaluateScript("received.name")?.toString(), "updateAgreementStatus")
        XCTAssertEqual(context.evaluateScript("received.params.agreedRequiredTerms === true")?.toBool(), true)
        XCTAssertEqual(context.evaluateScript("received.params.terms.length")?.toInt32(), 1)
        XCTAssertEqual(context.evaluateScript("received.params.terms[0].id")?.toString(), termId)
        XCTAssertEqual(context.evaluateScript("received.params.terms[0].agreed === false")?.toBool(), true)
        XCTAssertEqual(context.evaluateScript("received.params.terms[0].required === true")?.toBool(), true)
    }
}

private enum EvaluatedScripts {
    static var scripts: [String] = []

    static func record(while evaluate: () -> Void) -> [String] {
        scripts = []
        exchangeEvaluateJavaScript()
        defer { exchangeEvaluateJavaScript() }
        evaluate()
        return scripts
    }

    private static func exchangeEvaluateJavaScript() {
        guard let original = class_getInstanceMethod(
            WKWebView.self,
            NSSelectorFromString("evaluateJavaScript:completionHandler:")
        ), let recording = class_getInstanceMethod(
            WKWebView.self,
            #selector(WKWebView.recordingEvaluateJavaScript(_:completionHandler:))
        ) else { return }
        method_exchangeImplementations(original, recording)
    }
}

private extension WKWebView {
    @objc func recordingEvaluateJavaScript(_ script: String, completionHandler: ((Any?, Error?) -> Void)?) {
        EvaluatedScripts.scripts.append(script)
        recordingEvaluateJavaScript(script, completionHandler: completionHandler)
    }
}
