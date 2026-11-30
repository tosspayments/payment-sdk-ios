//
//  RootViewController.swift
//  UIKitExample
//
//  Created by 김진규 on 2022/12/21.
//  Copyright © 2022 TossPayments, Inc. All rights reserved.
//

import UIKit

final class RootViewController: ViewController {
    private lazy var clientKeyField: TextField = {
        let textField = TextField()
        textField.title = "Client Key"
        textField.text = Environment.clientKey
        textField.textField.addTarget(self, action: #selector(textFieldDidChanged(_:)), for: .editingChanged)
        
        return textField
    }()
    
    private lazy var customerKeyField: TextField = {
        let textField = TextField()
        textField.title = "Customer Key"
        textField.text = Environment.customerKey
        textField.textField.addTarget(self, action: #selector(textFieldDidChanged(_:)), for: .editingChanged)
        
        return textField
    }()
    
    private lazy var redirectURLField: TextField = {
        let textField = TextField()
        textField.title = "Redirect URL"
        textField.text = Environment.brandPayRedirectURL
        textField.textField.addTarget(self, action: #selector(textFieldDidChanged(_:)), for: .editingChanged)
        
        return textField
    }()
    
    private lazy var countryField: TextField = {
        let textField = TextField()
        textField.title = "Country"
        textField.text = Environment.countryName
        textField.textField.addTarget(self, action: #selector(textFieldDidChanged(_:)), for: .editingChanged)
        
        return textField
    }()
    
    private lazy var currencyField: TextField = {
        let textField = TextField()
        textField.title = "Currency"
        textField.text = Environment.currencyName
        textField.textField.addTarget(self, action: #selector(textFieldDidChanged(_:)), for: .editingChanged)
        
        return textField
    }()
    
    private lazy var stageField: TextField = {
        let textField = TextField()
        textField.title = "Stage"
        textField.text = Environment.stage
        textField.textField.addTarget(self, action: #selector(textFieldDidChanged(_:)), for: .editingChanged)
        
        return textField
    }()
    
    private lazy var variantKeyField: TextField = {
        let textField = TextField()
        textField.title = "Variant Key"
        textField.text = Environment.variantKey
        textField.textField.addTarget(self, action: #selector(textFieldDidChanged(_:)), for: .editingChanged)
        
        return textField
    }()
    
    private lazy var resetButton = Button()
    private lazy var paymentButton = Button()
    private lazy var widgetButton = Button()
    private lazy var overlayLogButton = Button()
    private lazy var alipayButton = Button()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        stackView.addArrangedSubview(clientKeyField)
        stackView.addArrangedSubview(customerKeyField)
        stackView.addArrangedSubview(redirectURLField)
        stackView.addArrangedSubview(countryField)
        stackView.addArrangedSubview(currencyField)
        stackView.addArrangedSubview(stageField)
        stackView.addArrangedSubview(variantKeyField)
        stackView.addArrangedSubview(resetButton)
        stackView.addArrangedSubview(paymentButton)
        stackView.addArrangedSubview(widgetButton)
        stackView.addArrangedSubview(overlayLogButton)
        stackView.addArrangedSubview(alipayButton)
        
        resetButton.title = "리셋"
        paymentButton.title = "일반결제 테스트"
        widgetButton.title = "위젯 테스트"
        overlayLogButton.title = "로그 토글"
        alipayButton.title = "알리페이"
        
        resetButton.addTarget(self, action: #selector(resetClientKey), for: .touchUpInside)
        paymentButton.addTarget(self, action: #selector(일반결제실행), for: .touchUpInside)
        widgetButton.addTarget(self, action: #selector(위젯실행), for: .touchUpInside)
        overlayLogButton.addTarget(self, action: #selector(오버레이로그화면토글), for: .touchUpInside)
        alipayButton.addTarget(self, action: #selector(showAlipay), for: .touchUpInside)
    }
    
    // swiftlint:disable:next identifier_name
    @objc func 일반결제실행() {
        navigationController?.pushViewController(PaymentsViewController(), animated: true)
    }
    
    // swiftlint:disable:next identifier_name
    @objc func 위젯실행() {
        navigationController?.pushViewController(PaymentWidgetViewController(), animated: true)
    }
    
    @objc func showAlipay() {
        navigationController?.pushViewController(AlipayViewController(), animated: true)
    }
    
    // swiftlint:disable:next identifier_name
    @objc func 오버레이로그화면토글() {
        OverlayLogDisplayManager.shared.isShowing.toggle()
    }

    @objc func textFieldDidChanged(_ sender: Any) {
        guard let superview = (sender as? UITextField)?.superview else { return }
        guard let text = (sender as? UITextField)?.text else { return }
        switch superview {
        case clientKeyField:
            Environment.clientKey = text
        case customerKeyField:
            Environment.customerKey = text
        case redirectURLField:
            Environment.brandPayRedirectURL = text
        case countryField:
            Environment.countryName = text
        case currencyField:
            Environment.currencyName = text
        case stageField:
            Environment.stage = text
        case variantKeyField:
            Environment.variantKey = text
        default:
            break
        }
    }
    
    @objc func resetClientKey() {
        clientKeyField.text = Environment.Constant.defaultClientKey
        Environment.clientKey = Environment.Constant.defaultClientKey
        Environment.customerKey = Environment.Constant.defaultCustomerKey
        customerKeyField.text = Environment.customerKey
        redirectURLField.text = Environment.Constant.defaultBrandpayRedirectURL
        Environment.brandPayRedirectURL = Environment.Constant.defaultBrandpayRedirectURL
        countryField.text = Environment.Constant.defaultCountryName
        Environment.currencyName = Environment.Constant.defaultCountryName
        currencyField.text = Environment.Constant.defaultCurrencyName
        Environment.currencyName = Environment.Constant.defaultCurrencyName
        stageField.text = Environment.Constant.defaultStage
        Environment.stage = Environment.Constant.defaultStage
        variantKeyField.text = Environment.Constant.defaultVariantKey
        Environment.variantKey = Environment.Constant.defaultVariantKey
    }
}
