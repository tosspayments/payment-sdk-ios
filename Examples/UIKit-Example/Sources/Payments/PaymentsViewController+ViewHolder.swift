//
//  ViewController+ViewHolder.swift
//  UIKitExample
//
//  Created by 김진규 on 2022/09/27.
//

#if canImport(UIKit)
import UIKit

extension PaymentsViewController {
    class ViewHolder {
        var paymentMethodLabel: UILabel!
        var paymentInfoLabel: UILabel!
        var pickerView: UIPickerView!
        var button: UIButton!
        
        func installViews(at view: UIView) {
            let paymentMethodLabel = UILabel()
            paymentMethodLabel.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(paymentMethodLabel)
            NSLayoutConstraint.activate([
                paymentMethodLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
                paymentMethodLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
                paymentMethodLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24)
            ])
            self.paymentMethodLabel = paymentMethodLabel
            
            let paymentInfoLabel = UILabel()
            paymentInfoLabel.translatesAutoresizingMaskIntoConstraints = false
            paymentInfoLabel.numberOfLines = 0
            view.addSubview(paymentInfoLabel)
            NSLayoutConstraint.activate([
                paymentInfoLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
                paymentInfoLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
                paymentInfoLabel.topAnchor.constraint(equalTo: paymentMethodLabel.bottomAnchor, constant: 8)
            ])
            self.paymentInfoLabel = paymentInfoLabel
            
            let pickerView = UIPickerView()
            view.addSubview(pickerView)
            pickerView.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                pickerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                pickerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                paymentInfoLabel.bottomAnchor.constraint(lessThanOrEqualTo: pickerView.topAnchor)
            ])
            self.pickerView = pickerView
            
            let button = UIButton()
            button.backgroundColor = .systemBlue
            button.setTitle("시작", for: .normal)
            button.titleLabel?.font = UIFont.systemFont(ofSize: 17)
            button.layer.cornerRadius = 16
            
            view.addSubview(button)
            button.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                button.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
                button.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
                button.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
                button.heightAnchor.constraint(equalToConstant: 56),
                pickerView.bottomAnchor.constraint(equalTo: button.topAnchor, constant: -24)
            ])
            self.button = button
        }
    }
}

#endif
