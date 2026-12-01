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

    func decision(for url: URL?, toMainFrame: Bool) -> PaymentNavigationDecision {
        guard let url = url, let scheme = url.scheme?.lowercased() else { return .allow }
        switch scheme {
        case "https", "about":
            return .allow
        case "http":
            return BridgeOrigin(url: url) == plainHTTPOrigin ? .allow : .cancel
        case WebConstants.resultScheme:
            return resultDecision(for: url, toMainFrame: toMainFrame)
        case "javascript", "file", "content", "data":
            return .cancel
        default:
            return .openExternally(url)
        }
    }

    private func resultDecision(for url: URL, toMainFrame: Bool) -> PaymentNavigationDecision {
        guard let orderId = resultOrderId, toMainFrame else { return .cancel }
        switch url.host?.lowercased() {
        case WebConstants.successHost:
            return successDecision(for: url, orderId: orderId)
        case WebConstants.failHost:
            return .fail(url)
        default:
            return .cancel
        }
    }

    private func successDecision(for url: URL, orderId: String) -> PaymentNavigationDecision {
        let values = PaymentNavigationPolicy.orderIdValues(in: url)
        if values.allSatisfy({ $0.isEmpty }) {
            return PaymentNavigationPolicy.missingOrderIdFailURL(orderId: orderId).map { .fail($0) } ?? .cancel
        }
        guard values.count == 1, let value = values.first else { return .cancel }
        return value == orderId || value == orderId.removingPercentEncoding ? .success(url) : .cancel
    }

    private static func plainHTTPOrigin(of baseURL: URL) -> BridgeOrigin? {
        guard baseURL.scheme?.lowercased() == "http" else { return nil }
        return BridgeOrigin(url: baseURL)
    }

    private static func orderIdValues(in url: URL) -> [String] {
        let queryItems = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        return queryItems.filter { $0.name == "orderId" }.map { $0.value ?? "" }
    }

    private static func missingOrderIdFailURL(orderId: String) -> URL? {
        var components = URLComponents(string: WebConstants.failURL)
        components?.queryItems = [
            URLQueryItem(name: "code", value: "INVALID_PAYMENT_RESULT"),
            URLQueryItem(name: "message", value: "결제 결과에 주문번호가 없습니다"),
            URLQueryItem(name: "orderId", value: orderId)
        ]
        return components?.url
    }
}
