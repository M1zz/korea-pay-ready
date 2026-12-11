import Foundation

/// Taxi fare rules for one region. Values come from fare-rules.json (Phase 4), never hardcoded.
struct FareRule: Codable, Sendable {
    struct NightSurcharge: Codable, Sendable {
        /// Local start time "HH:mm" (Asia/Seoul).
        let start: String
        /// Local end time "HH:mm" (Asia/Seoul).
        let end: String
        let multiplier: Double
    }

    let region: String
    let baseFare: Int
    let baseDistanceMeters: Int
    let distanceUnitMeters: Int
    let distanceUnitFare: Int
    let timeUnitSeconds: Int
    let timeUnitFare: Int
    let slowSpeedThresholdKmh: Double
    let nightSurcharges: [NightSurcharge]
    let outOfCitySurcharge: Double
    let effectiveFrom: String
    let sourceURL: URL
    let lastVerified: String
}

struct FareEstimate: Codable, Hashable, Sendable {
    let min: Int
    let max: Int
    let assumptions: [String]
}

/// A place picked for a ride. Coordinates only; no address history is uploaded.
struct RidePlace: Codable, Hashable, Sendable {
    let name: String
    let latitude: Double
    let longitude: Double
}

/// One taxi ride the visitor logged, kept on device.
struct RideLog: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    let origin: RidePlace
    let destination: RidePlace
    let estimate: FareEstimate
    var actualFare: Int?
    let startedAt: Date
    var endedAt: Date?
}
