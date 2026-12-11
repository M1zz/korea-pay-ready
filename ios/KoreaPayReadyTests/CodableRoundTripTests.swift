import Foundation
import Testing
@testable import KoreaPayReady

/// Domain types are shared with the backend and the web kit as JSON, so they must survive a round trip.
struct CodableRoundTripTests {
    private func roundTrip<T: Codable & Equatable>(_ value: T) throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded = try decoder.decode(T.self, from: encoder.encode(value))
        #expect(decoded == value)
    }

    /// Whole seconds, because ISO 8601 drops fractions.
    private let date = Date(timeIntervalSince1970: 1_796_000_000)

    @Test(arguments: PaymentMethod.allCases)
    func paymentMethod(_ method: PaymentMethod) throws {
        try roundTrip(method)
    }

    @Test func merchant() throws {
        try roundTrip(Merchant(
            id: "m1", nameKo: "가게", nameEn: "Shop", category: "food",
            latitude: 37.56, longitude: 126.98, district: "Jung-gu", source: .merchantVerified
        ))
    }

    @Test func paymentReport() throws {
        try roundTrip(PaymentReport(
            merchantId: "m1", method: .applePay, outcome: .failed,
            cardBrand: .visa, createdAt: date, installId: UUID()
        ))
        try roundTrip(PaymentReport(merchantId: "m1", method: .cashOnly, outcome: .worked, createdAt: date, installId: UUID()))
    }

    @Test func acceptanceStatus() throws {
        for status in [AcceptanceStatus.works, .mixed, .fails, .unverified] {
            try roundTrip(status)
        }
    }

    @Test func rideLog() throws {
        let place = RidePlace(name: "Myeongdong", latitude: 37.56, longitude: 126.98)
        try roundTrip(RideLog(
            id: UUID(),
            origin: place,
            destination: RidePlace(name: "Seongsu", latitude: 37.54, longitude: 127.05),
            estimate: FareEstimate(min: 10_000, max: 14_000, assumptions: ["sample"]),
            actualFare: 12_000,
            startedAt: date,
            endedAt: date.addingTimeInterval(1_200)
        ))
    }
}
