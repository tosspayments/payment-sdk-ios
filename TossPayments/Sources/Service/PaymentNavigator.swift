#if canImport(UIKit)
import UIKit
import WebKit

final class PaymentNavigator {
    private let policy: PaymentNavigationPolicy
    private var didDeliverResult = false

    init(policy: PaymentNavigationPolicy) {
        self.policy = policy
    }

    func actionPolicy(
        for navigationAction: WKNavigationAction,
        onSuccess: ((URL) -> Void)? = nil,
        onFail: ((URL) -> Void)? = nil
    ) -> WKNavigationActionPolicy {
        return actionPolicy(
            for: navigationAction.request.url,
            fromMainFrame: navigationAction.sourceFrame.isMainFrame,
            toMainFrame: navigationAction.targetFrame?.isMainFrame ?? false,
            onSuccess: onSuccess,
            onFail: onFail
        )
    }

    func actionPolicy(
        for url: URL?,
        fromMainFrame: Bool,
        toMainFrame: Bool,
        onSuccess: ((URL) -> Void)?,
        onFail: ((URL) -> Void)?
    ) -> WKNavigationActionPolicy {
        let decision = policy.decision(for: url, fromMainFrame: fromMainFrame, toMainFrame: toMainFrame)
        switch decision {
        case .allow:
            return .allow
        case .cancel:
            return .cancel
        case .success(let url):
            deliverOnce { onSuccess?(url) }
            return .cancel
        case .fail(let url):
            deliverOnce { onFail?(url) }
            return .cancel
        case .openExternally(let url):
            open(url)
            return .cancel
        }
    }

    private func deliverOnce(_ deliver: () -> Void) {
        guard !didDeliverResult else { return }
        didDeliverResult = true
        deliver()
    }

    private func open(_ url: URL) {
        UIApplication.shared.open(url, options: [:]) { success in
            if !success {
                self.openAppStore(forScheme: url.scheme)
            }
        }
    }

    private func openAppStore(forScheme scheme: String?) {
        guard let scheme = scheme,
              let appStoreURLString = AppSchemeManager.appStoreUrlFrom(scheme: scheme),
              let appStoreURL = URL(string: appStoreURLString) else {
            return
        }
        UIApplication.shared.open(appStoreURL)
    }
}

final class NavigationOnlyDelegate: NSObject, WKNavigationDelegate {
    private let navigator: PaymentNavigator

    init(baseURL: URL?) {
        self.navigator = PaymentNavigator(policy: PaymentNavigationPolicy(resultOrderId: nil, baseURL: baseURL))
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        decisionHandler(navigator.actionPolicy(for: navigationAction))
    }
}

#endif
