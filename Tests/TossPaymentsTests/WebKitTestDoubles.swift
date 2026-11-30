import ObjectiveC
import WebKit

enum RegisteredScriptHandlers {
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

final class PageMessage: WKScriptMessage {
    private let messageBody: Any

    init(body: Any) {
        messageBody = body
        super.init()
    }

    override var body: Any { messageBody }
}

final class MainFrameNavigationAction: WKNavigationAction {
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
