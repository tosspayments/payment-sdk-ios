//
//  File.swift
//  
//
//  Created by 김진규 on 2022/12/21.
//

#if canImport(UIKit)
import UIKit
import WebKit

class WidgetService: NSObject, PaymentServiceProtocol {
    let htmlString: String
    let baseURL: URL
    let orderId: String
    init(
        htmlString: String,
        baseURL: URL,
        orderId: String
    ) {
        self.htmlString = htmlString
        self.baseURL = baseURL
        self.orderId = orderId
        self.navigator = PaymentNavigator(
            policy: PaymentNavigationPolicy(resultOrderId: orderId, baseURL: baseURL)
        )
    }
    
    var failURLHandler: ((URL) -> Void)?
    var successURLHandler: ((URL) -> Void)?
    private let navigator: PaymentNavigator
}

extension WidgetService: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        handleError(error)
    }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        handleError(error)
    }
    
    
    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        decisionHandler(navigator.actionPolicy(
            for: navigationAction,
            onSuccess: successURLHandler,
            onFail: failURLHandler
        ))
    }
    
    func webView(
        _ webView: WKWebView,
        didFinish navigation: WKNavigation!
    ) {
    }
}

extension WidgetService {
    
    private func handleError(_ error: Error) {
        let errorCode = (error as NSError).code
        let errorMessage = error.localizedDescription
        if let url = URL(string: """
            tosspayments://fail?errorCode=\(errorCode)&errorMessage=\(errorMessage)&orderId=unknown
            """) {
            failURLHandler?(url)
        }
    }
}

#endif
