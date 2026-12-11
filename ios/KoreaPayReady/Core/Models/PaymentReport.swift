import Foundation

/// An anonymous "it worked / it didn't" report after a visitor tried to pay.
struct PaymentReport: Codable, Identifiable, Hashable, Sendable {
    enum Outcome: String, Codable, Sendable {
        case worked
        case failed
    }

    let id: UUID
    let merchantId: String
    let method: PaymentMethod
    let outcome: Outcome
    let cardBrand: CardBrand?
    let createdAt: Date
    let installId: UUID

    init(
        id: UUID = UUID(),
        merchantId: String,
        method: PaymentMethod,
        outcome: Outcome,
        cardBrand: CardBrand? = nil,
        createdAt: Date = .now,
        installId: UUID
    ) {
        self.id = id
        self.merchantId = merchantId
        self.method = method
        self.outcome = outcome
        self.cardBrand = cardBrand
        self.createdAt = createdAt
        self.installId = installId
    }
}

/// What we tell the visitor about a merchant + payment method.
enum AcceptanceStatus: String, Codable, Sendable {
    case works
    case mixed
    case fails
    case unverified
}
