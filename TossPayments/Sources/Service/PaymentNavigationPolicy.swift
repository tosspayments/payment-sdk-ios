import Foundation

enum PaymentNavigationDecision: Equatable {
    case allow
    case cancel
    case success(URL)
    case fail(URL)
    case openExternally(URL)
}

struct PaymentNavigationPolicy {
    private let resultOrderId: String?
    private let plainHTTPOrigin: BridgeOrigin?

    init(resultOrderId: String?, baseURL: URL?) {
        self.resultOrderId = resultOrderId
        self.plainHTTPOrigin = baseURL.flatMap(PaymentNavigationPolicy.plainHTTPOrigin)
    }

    func decision(for url: URL?, fromMainFrame: Bool, toMainFrame: Bool) -> PaymentNavigationDecision {
        guard let url = url, let scheme = url.scheme?.lowercased() else { return .allow }
        switch scheme {
        case "https", "about":
            return .allow
        case "http":
            return BridgeOrigin(url: url) == plainHTTPOrigin ? .allow : .cancel
        case WebConstants.resultScheme:
            return resultDecision(for: url, betweenMainFrames: fromMainFrame && toMainFrame)
        case "javascript", "file", "content", "data":
            return .cancel
        default:
            return .openExternally(url)
        }
    }

    private func resultDecision(for url: URL, betweenMainFrames: Bool) -> PaymentNavigationDecision {
        guard let orderId = resultOrderId, !orderId.isEmpty, betweenMainFrames else { return .cancel }
        switch url.host?.lowercased() {
        case WebConstants.successHost:
            return PaymentNavigationPolicy.hasOrderId(orderId, in: url) ? .success(url) : .cancel
        case WebConstants.failHost:
            return .fail(url)
        default:
            return .cancel
        }
    }

    private static func plainHTTPOrigin(of baseURL: URL) -> BridgeOrigin? {
        guard baseURL.scheme?.lowercased() == "http" else { return nil }
        return BridgeOrigin(url: baseURL)
    }

    private static func hasOrderId(_ orderId: String, in url: URL) -> Bool {
        let queryItems = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        let values = queryItems.filter { $0.name == "orderId" }.map { $0.value ?? "" }
        guard values.count == 1, let value = values.first else { return false }
        return value == orderId || value == orderId.removingPercentEncoding
    }
}
