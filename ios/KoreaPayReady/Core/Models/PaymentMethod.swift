import Foundation

/// A way a visitor can pay. Names are shared with the backend and the merchant web kit.
enum PaymentMethod: String, Codable, CaseIterable, Identifiable, Sendable {
    case foreignCard
    case applePay
    case alipayPlus
    case wechatPay
    case cashOnly
    case koreanCardOnly

    var id: String { rawValue }

    /// Methods a visitor can report as "worked" or "didn't work".
    static let reportable: [PaymentMethod] = [.foreignCard, .applePay, .alipayPlus, .wechatPay]

    var title: LocalizedStringResource {
        switch self {
        case .foreignCard: "Foreign card"
        case .applePay: "Apple Pay"
        case .alipayPlus: "Alipay+"
        case .wechatPay: "WeChat Pay"
        case .cashOnly: "Cash only"
        case .koreanCardOnly: "Korean cards only"
        }
    }

    var systemImage: String {
        switch self {
        case .foreignCard: "creditcard"
        case .applePay: "apple.logo"
        case .alipayPlus: "qrcode"
        case .wechatPay: "message"
        case .cashOnly: "banknote"
        case .koreanCardOnly: "creditcard.trianglebadge.exclamationmark"
        }
    }
}

enum CardBrand: String, Codable, CaseIterable, Identifiable, Sendable {
    case visa
    case mastercard
    case amex
    case jcb
    case unionPay
    case discover

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .visa: "Visa"
        case .mastercard: "Mastercard"
        case .amex: "American Express"
        case .jcb: "JCB"
        case .unionPay: "UnionPay"
        case .discover: "Discover"
        }
    }
}

enum PhoneOS: String, Codable, CaseIterable, Sendable {
    case iOS
    case android
}
