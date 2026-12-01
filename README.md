# 토스페이먼츠 iOS SDK

<img src="https://img.shields.io/badge/Swift-F05138?style=flat-square&logo=Swift&logoColor=white"/>

토스페이먼츠 iOS SDK를 위한 모노레포입니다. 토스페이먼츠 [결제창](https://docs.tosspayments.com/guides/payment/integration), [결제위젯](https://docs.tosspayments.com/guides/payment-widget/overview)을 iOS 앱에 연동하세요.

## 설치하기

### 요구 사항

토스페이먼츠 iOS SDK를 설치하기 전에 최소 요구 사항을 확인하세요.

- iOS 11.0 이상
- Swift 5.0 이상
- Xcode 12.5.1 이상

### CocoaPods로 설치하기

프로젝트 폴더에 있는 Podfile에 아래와 같이 토스페이먼츠 iOS SDK를 추가하세요. Podfile을 저장하고 `pod install` 커맨드를 실행하세요.

> CocoaPods trunk 가 2026-12-02 부터 읽기 전용이라 CocoaPods 로는 0.1.36 까지만 제공합니다. 이후 버전은 Swift Package Manager(SPM) 로 설치하세요. ([CocoaPods 공지](https://blog.cocoapods.org/CocoaPods-Specs-Repo/))

```
pod 'TossPayments'
```

### Swift Package Manager(SPM)로 설치하기
[토스페이먼츠 개발자 센터](https://docs.tosspayments.com/sdk/v2/widget-ios#swift-package-managerspm로-설치하기)

## 시작하기

### 연동 가이드

* [결제창 연동하기](https://docs.tosspayments.com/guides/payment/integration): 결제창에서 고객이 결제수단을 선택하고, 결제 정보를 입력해서 결제를 완료합니다. 
* [결제위젯 연동하기](https://docs.tosspayments.com/guides/payment-widget/integration): 토스페이먼츠에서 수많은 상점을 분석하여 만든 최적의 주문서 UI입니다.

### 하위 주문 정보 전달하기

하위 상점별 주문 정보가 필요하면 `subOrders`에 `SubOrder` 배열을 전달하세요.

```swift
let subOrder = SubOrder(
    merchantBusinessNumber: "1234567890",
    merchantName: "토스 상점",
    merchantAddress: SubOrder.MerchantAddress(
        country: "KR",
        postalCode: "06133",
        address: "서울특별시 강남구 테헤란로",
        detailAddress: "10층"
    ),
    orderName: "하위 주문"
)

let widgetPaymentInfo = DefaultWidgetPaymentInfo(
    orderId: UUID().uuidString,
    orderName: "토스페이먼츠 세트",
    subOrders: [subOrder]
)
```

### 결제 결과 처리하기

`TossPaymentsResult.Success`는 결제 인증 결과입니다. 이 값을 받은 것만으로는 결제가 완료되지 않습니다.

1. 앱은 `paymentKey`, `orderId`, `amount`를 가맹점 서버로 보냅니다.
2. 가맹점 서버는 `orderId`와 `amount`가 서버에 저장한 주문 정보와 같은지 확인합니다.
3. 값이 같으면 가맹점 서버에서 [결제 승인 API](https://docs.tosspayments.com/reference#결제-승인)를 호출합니다. 승인 응답을 받아야 결제가 완료됩니다.

앱이 받은 금액을 그대로 믿지 말고, 반드시 서버에 저장한 주문 금액과 비교하세요. 시크릿 키는 앱에 넣지 않고 서버에서만 사용합니다.

### customerKey 정하기

결제위젯의 `customerKey`는 구매자를 식별하는 값입니다.

- 구매자마다 다른 값을, 다른 사람이 추측할 수 없게 만드세요. UUID처럼 무작위성이 충분한 값을 가맹점 서버에서 발급해 회원과 연결해 두는 방식을 권장합니다.
- 이메일, 전화번호, 순서대로 늘어나는 회원 번호처럼 알아내기 쉬운 값은 쓰지 마세요.
- 여러 구매자가 같은 값을 쓰지 않게 하세요. 샘플 프로젝트는 UUID를 만들어 기본값으로 씁니다.

### 운영 앱에서 주의할 점

- 결제 결과 URL, `paymentKey`, `orderId` 같은 결제 식별자를 로그로 남기지 마세요.
- `customerKey`처럼 기기에 보관해야 하는 값은 `UserDefaults`가 아닌 Keychain에 저장하세요.
- `TossPaymentsEnvironment.stage`는 기본값 `v1`을 그대로 쓰세요.

### 샘플 프로젝트

1. `payment-sdk-ios` 리포지토리를 클론하세요.
```
git clone https://github.com/tosspayments/payment-sdk-ios
```

2. `TossPayments.xcworkspace` 파일을 XCode로 실행하세요.

```
xed TossPayments.xcworkspace
```

3. `UIKit-Example`을 빌드하고 단말 또는 시뮬레이터에 설치하세요. 앱이 실행되면 Client Key, Customer Key 등 필요한 정보를 모두 수정하고 Stage 필드를 `v1`으로 설정하세요.

![토스페이먼츠 iOS SDK 예시](https://static.tosspayments.com/docs/github/ios-sample.png)
