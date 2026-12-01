//
//  File.swift
//  
//
//  Created by 김진규 on 2022/09/27.
//

#if canImport(UIKit)
import UIKit
import WebKit

protocol PaymentServiceProtocol: WKNavigationDelegate {
    var htmlString: String { get }
    var baseURL: URL { get }
    var orderId: String { get }
    var failURLHandler: ((URL) -> Void)? { get set }
    var successURLHandler: ((URL) -> Void)? { get set }
}

class TossPaymentsService: NSObject, PaymentServiceProtocol {
    private let clientKey: String
    private let paymentMethod: PaymentMethod
    private let paymentInfo: PaymentInfo
    let baseURL: URL = URL(string: "https://tosspayments.com")!
    init(
        clientKey: String,
        paymentMethod: PaymentMethod,
        paymentInfo: PaymentInfo
    ) {
        self.clientKey = clientKey
        self.paymentMethod = paymentMethod
        self.paymentInfo = paymentInfo
        self.orderId = paymentInfo.orderId
    }
    
    var failURLHandler: ((URL) -> Void)?
    var successURLHandler: ((URL) -> Void)?
    var orderId: String
    private lazy var navigator = PaymentNavigator(
        policy: PaymentNavigationPolicy(resultOrderId: orderId, baseURL: baseURL)
    )
    
    // 한번만 요청할 Javascript 요청 여부
    private var didEvaluateRequestPaymentJavascript: Bool = false
}

extension TossPaymentsService {
    var htmlString: String {
        """
        <!DOCTYPE html>
        <html lang="ko">

        <head>
            <meta charset="UTF-8">
            <meta http-equiv="X-UA-Compatible" content="IE=edge">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <script src="https://js.tosspayments.com/\(TossPaymentsEnvironment.scriptStage)"></script>
        </head>

        <body>
        </body>

        </html>
        """
    }
    
    var requestPaymentJavascript: String {
        let method = JavaScriptLiteral.string(paymentMethod.rawValue)
        let info = paymentInfo.requestJSONString ?? ""
        let javascriptString = """
        var tossPayments = TossPayments(\(JavaScriptLiteral.string(clientKey)));
        tossPayments.requestPayment(\(method), \(info));
        """
        return javascriptString
    }
    
    private func evaluateRequestPaymentJavascript(with webView: WKWebView) {
        if didEvaluateRequestPaymentJavascript { return }
        DispatchQueue.main.async {
            webView.evaluateJavaScript(self.requestPaymentJavascript)
            self.didEvaluateRequestPaymentJavascript = true
        }
    }
}

extension TossPaymentsService: WKNavigationDelegate {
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
        if webView.url?.absoluteString == "https://tosspayments.com/" {
            self.evaluateRequestPaymentJavascript(with: webView)
        }
    }
}

#endif
