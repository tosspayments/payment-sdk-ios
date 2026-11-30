//
//  GiftCertificate.swift
//
//
//  Created by 김진규 on 2022/09/28.
//

import Foundation

public enum GiftCertificatePaymentMethod: String {
    // swiftlint:disable identifier_name
    case 문화상품권
    case 도서문화상품권
    case 게임문화상품권
    case CULTURE_GIFT_CERTIFICATE
    case BOOK_GIFT_CERTIFICATE
    case GAME_GIFT_CERTIFICATE
    // swiftlint:enable identifier_name
    
    var paymentMethod: PaymentMethod {
        return .init(rawValue: rawValue) ?? .문화상품권
    }
}
