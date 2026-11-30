//
//  File.swift
//  
//
//  Created by 김진규 on 2022/10/14.
//

import Foundation

enum WebConstants {
    static var successURL: String { "\(resultScheme)://\(successHost)" }
    static var failURL: String { "\(resultScheme)://\(failHost)" }

    static let resultScheme = "tosspayments"
    static let successHost = "success"
    static let failHost = "fail"
}
