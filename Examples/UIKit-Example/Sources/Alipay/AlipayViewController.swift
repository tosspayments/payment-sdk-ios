//
//  AlipayViewController.swift
//  UIKit-Example
//
//  Created by 윤지수 on 2024/05/06.
//  Copyright © 2024 TossPayments, Inc. All rights reserved.
//

#if canImport(UIKit)
import UIKit
import TossPayments

class AlipayViewController: ViewController {
    private lazy var amount = 100.0
    private lazy var clientKeyField: TextField = {
        let textField = TextField()
        textField.title = "Client Key"
        textField.text = Environment.clientKey
        textField.textField.addTarget(self, action: #selector(textFieldDidChanged(_:)), for: .editingChanged)
        
        return textField
    }()
    private lazy var amountField: TextField = {
        let textField = TextField()
        textField.title = "금액(USD)"
        textField.text = "100"
        textField.textField.addTarget(self, action: #selector(textFieldDidChanged(_:)), for: .editingChanged)
        
        return textField
    }()
    private lazy var alipayButton = Button()
    private lazy var alipayHKButton = Button()
    private lazy var billeaseButton = Button()
    private lazy var boostButton = Button()
    private lazy var bpiButton = Button()
    private lazy var danaButton = Button()
    private lazy var gcashButton = Button()
    private lazy var rabbitLinePayButton = Button()
    private lazy var touchNGoButton = Button()
    private lazy var trueMoneyButton = Button()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        stackView.addArrangedSubview(clientKeyField)
        stackView.addArrangedSubview(amountField)
        
        stackView.addArrangedSubview(alipayButton)
        stackView.addArrangedSubview(alipayHKButton)
        stackView.addArrangedSubview(billeaseButton)
        stackView.addArrangedSubview(boostButton)
        stackView.addArrangedSubview(bpiButton)
        stackView.addArrangedSubview(danaButton)
        stackView.addArrangedSubview(gcashButton)
        stackView.addArrangedSubview(rabbitLinePayButton)
        stackView.addArrangedSubview(touchNGoButton)
        stackView.addArrangedSubview(trueMoneyButton)
        
        alipayButton.title = "ALIPAY 결제하기"
        alipayHKButton.title = "ALIPAYHK 결제하기"
        billeaseButton.title = "BILLEASE 결제하기"
        boostButton.title = "BOOST 결제하기"
        bpiButton.title = "BPI 결제하기"
        danaButton.title = "DANA 결제하기"
        gcashButton.title = "GCASH 결제하기"
        rabbitLinePayButton.title = "RABBIT_LINE_PAY 결제하기"
        touchNGoButton.title = "TOUCHNGO 결제하기"
        trueMoneyButton.title = "TRUEMONEY 결제하기"
        
        alipayButton.addTarget(self, action: #selector(ALIPAY_실행), for: .touchUpInside)
        alipayHKButton.addTarget(self, action: #selector(ALIPAYHK_실행), for: .touchUpInside)
        billeaseButton.addTarget(self, action: #selector(BILLEASE_실행), for: .touchUpInside)
        boostButton.addTarget(self, action: #selector(BOOST_실행), for: .touchUpInside)
        bpiButton.addTarget(self, action: #selector(BPI_실행), for: .touchUpInside)
        danaButton.addTarget(self, action: #selector(DANA_실행), for: .touchUpInside)
        gcashButton.addTarget(self, action: #selector(GCASH_실행), for: .touchUpInside)
        rabbitLinePayButton.addTarget(self, action: #selector(RABBIT_LINE_PAY_실행), for: .touchUpInside)
        touchNGoButton.addTarget(self, action: #selector(TOUCHNGO_실행), for: .touchUpInside)
        trueMoneyButton.addTarget(self, action: #selector(TRUEMONEY_실행), for: .touchUpInside)
    }
    
    @objc func textFieldDidChanged(_ sender: Any) {
        guard let superview = (sender as? UITextField)?.superview else { return }
        guard let text = (sender as? UITextField)?.text else { return }
        switch superview {
        case clientKeyField:
            Environment.clientKey = text
        case amountField:
            amount = Double(text) ?? 100.0
        default:
            break
        }
    }
    
    @objc func ALIPAY_실행() {
      requestTossPayment(provider: "ALIPAY")
    }
    @objc func ALIPAYHK_실행() {
      requestTossPayment(provider: "ALIPAYHK")
    }
    @objc func BILLEASE_실행() {
      requestTossPayment(provider: "BILLEASE")
    }
    @objc func BOOST_실행() {
      requestTossPayment(provider: "BOOST")
    }
    @objc func BPI_실행() {
      requestTossPayment(provider: "BPI")
    }
    @objc func DANA_실행() {
      requestTossPayment(provider: "DANA")
    }
    @objc func GCASH_실행() {
      requestTossPayment(provider: "GCASH")
    }
    @objc func RABBIT_LINE_PAY_실행() {
      requestTossPayment(provider: "RABBIT_LINE_PAY")
    }
    @objc func TOUCHNGO_실행() {
      requestTossPayment(provider: "TOUCHNGO")
    }
    @objc func TRUEMONEY_실행() {
      requestTossPayment(provider: "TRUEMONEY")
    }
    
    func requestTossPayment(provider: String) {
        let tossPayments = TossPayments(clientKey: Environment.clientKey)
        tossPayments.delegate = self
        let orderId = randomString(length: 10)
        tossPayments.requestPayment(PaymentMethod.해외간편결제, ForeignEasyPayPaymentInfo(
            amount: amount,
            orderId: orderId,
            orderName: "토스 티셔츠 외 2건",
            provider: provider,
            currency: "USD",
            country: "US",
            pendingUrl: "tosspaymentexample://pending",
            customerName: "박토스"
        ), on: self)
    }
    
    func randomString(length: Int) -> String {
        let letters = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<length).map { _ in letters.randomElement()! })
    }
}

extension AlipayViewController: TossPaymentsDelegate {
    func handleSuccessResult(_ success: TossPaymentsResult.Success) {
        let title = "TossPayments 요청에 성공하였습니다."
        let message = """
        didSucceedRequestPayment
        paymentKey: \(success.paymentKey)
        orderId: \(success.orderId)
        amount: \(success.amount)
        """
        showAlert(title: title, message: message)
    }
    
    func handleFailResult(_ fail: TossPaymentsResult.Fail) {
        let title = "TossPayments 요청에 실패하였습니다."
        let message = """
        didFailRequestPayment
        errorCode: \(fail.errorCode)
        errorMessage: \(fail.errorMessage)
        orderId: \(fail.orderId)
        """
        showAlert(title: title, message: message)
    }
    
    private func showAlert(title: String, message: String) {
        let alertController = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert)
        alertController.addAction(
            UIAlertAction(
                title: "클립보드에 복사하기",
                style: .destructive,
                handler: { _ in
                    UIPasteboard.general.string = message
                }
            )
        )
        alertController.addAction(UIAlertAction(title: "확인", style: .default))
        present(alertController, animated: true)
    }
}

#endif
