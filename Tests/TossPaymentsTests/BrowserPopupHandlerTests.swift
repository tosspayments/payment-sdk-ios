import WebKit
import XCTest
@testable import TossPayments

final class BrowserPopupHandlerTests: XCTestCase {
    func test_팝업_WebView는_부모의_사용자_스크립트와_navigationDelegate를_물려받지_않는다() {
        let parentDelegate = NavigationOnlyDelegate(baseURL: nil)
        let parentConfiguration = WKWebViewConfiguration()
        parentConfiguration.userContentController.addUserScript(
            WKUserScript(source: "var parentOnly = true;", injectionTime: .atDocumentEnd, forMainFrameOnly: true)
        )
        let parent = WKWebView(frame: .zero, configuration: parentConfiguration)
        parent.navigationDelegate = parentDelegate
        let popupConfiguration = WKWebViewConfiguration()
        popupConfiguration.userContentController = parent.configuration.userContentController

        let popup = PopupHandlerStub().createPopupWindow(parentWebView: parent, configuration: popupConfiguration)

        XCTAssertEqual(parent.configuration.userContentController.userScripts.count, 1)
        XCTAssertTrue(popup.configuration.userContentController.userScripts.isEmpty)
        XCTAssertFalse(popup.configuration.userContentController === parent.configuration.userContentController)
        XCTAssertNotNil(popup.navigationDelegate)
        XCTAssertFalse(popup.navigationDelegate === parentDelegate)
    }
}

private struct PopupHandlerStub: BrowserPopupHandler {}
