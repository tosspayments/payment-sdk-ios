//
//  File.swift
//  
//
//  Created by 김진규 on 2023/01/26.
//

import Foundation

public enum TossPaymentsResult {
    /// 결제 인증 결과입니다. 이 값을 받은 것만으로는 결제가 완료되지 않습니다.
    /// 가맹점 서버에서 `orderId`와 `amount`가 주문 정보와 같은지 확인한 뒤 결제 승인 API를 호출해야 결제가 완료됩니다.
    public struct Success: Equatable {
        
        /// 결제 식별자
        public let paymentKey: String
        
        /// 주문 식별자
        public let orderId: String
        
        /// 결제 금액
        public let amount: Double
        
        /// 추가 parameters
        public let additionalParameters: [String: String]?
    }
    
    public struct Fail: Equatable, Decodable {
        
        /// 결제 실패코드
        public let errorCode: String
        
        /// 결제 실패메세지
        public let errorMessage: String
        
        /// 주문 식별자
        public let orderId: String?
    }
}
