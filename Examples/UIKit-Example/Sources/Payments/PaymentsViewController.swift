//
//  ViewController.swift
//  UIKitExample
//
//  Created by 김진규 on 2022/09/27.
//

#if canImport(UIKit)
import UIKit
import TossPayments

private enum Constants {
    static let clientKey: String = Environment.clientKey
    static let 테스트결제정보: PaymentInfo = DefaultPaymentInfo(
        amount: 1000,
        orderId: "9lD0azJWxjBY0KOIumGzH",
        orderName: "토스 티셔츠 외 2건",
        customerName: "박토스"
    )
}

class PaymentsViewController: UIViewController {
    var selectedPaymentMethod: PaymentMethod? {
        didSet {
            guard let selectedPaymentMethod = selectedPaymentMethod else { return}
            let paymentMethodLabelText: String = "입력한 결제수단: \(selectedPaymentMethod.rawValue)"
            viewHolder.paymentMethodLabel.text = paymentMethodLabelText
        }
    }
    var selectedPaymentInfo: PaymentInfo? {
        didSet {
            guard let selectedPaymentInfo = selectedPaymentInfo else { return }
            let paymentInfoLabelText: String = """
                입력한 결제정보:
                \(selectedPaymentInfo.orderedInfo)
                """
            viewHolder.paymentInfoLabel.text = paymentInfoLabelText
        }
    }
    
    private let viewHolder = ViewHolder()
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if #available(iOS 13.0, *) {
            view.backgroundColor = .systemBackground
        } else {
            view.backgroundColor = .white
        }
        title = "TossPayments 테스트 페이지"
        viewHolder.installViews(at: view)
        
        viewHolder.pickerView.dataSource = self
        viewHolder.pickerView.delegate = self
        
        viewHolder.button.addTarget(self, action: #selector(didTabActionButton(_:)), for: .touchUpInside)
        
        selectedPaymentMethod = PaymentMethod.allCases.first
        selectedPaymentInfo = Constants.테스트결제정보
    }

    @objc func didTabActionButton(_ sender: Any) {
        requestTossPayments()
    }
    
    func requestTossPayments() {
        guard let selectedPaymentMethod = selectedPaymentMethod,
              !selectedPaymentMethod.rawValue.isEmpty else {
            showAlertEmpty결제수단()
            return
        }
        guard let selectedPaymentInfo = selectedPaymentInfo else {
            return
        }
        
        let tossPayments = TossPayments(clientKey: Constants.clientKey)
        tossPayments.delegate = self
        tossPayments.requestPayment(selectedPaymentMethod, selectedPaymentInfo, on: self)
    }
}

#endif
