import Foundation

/// Follows a ride piece by piece the way a Korean taxi meter does:
/// slower than the threshold speed, time is charged; faster, distance is charged.
/// Each piece gets the surcharge of the time it happened.
struct FareMeter: Sendable {
    let rule: FareRule
    let leavesCity: Bool
    private(set) var distanceMeters: Double = 0
    private var amount: Double

    init(rule: FareRule, start: Date, leavesCity: Bool = false) {
        self.rule = rule
        self.leavesCity = leavesCity
        amount = Double(rule.baseFare) * FareEngine.multiplier(at: start, rule: rule, leavesCity: leavesCity)
    }

    /// What the meter would show now, rounded like the real one.
    var fare: Int { FareEngine.roundedFare(amount) }

    /// Adds one stretch of the ride, e.g. between two location updates.
    mutating func record(meters: Double, seconds: TimeInterval, at date: Date = .now) {
        guard meters >= 0, seconds >= 0 else { return }
        let baseLeft = max(0, Double(rule.baseDistanceMeters) - distanceMeters)
        distanceMeters += meters

        let speedKmh = seconds > 0 ? meters / seconds * 3.6 : .infinity
        let units: Double
        if speedKmh < rule.slowSpeedThresholdKmh {
            units = seconds / Double(rule.timeUnitSeconds) * Double(rule.timeUnitFare)
        } else {
            units = max(0, meters - baseLeft) / Double(rule.distanceUnitMeters) * Double(rule.distanceUnitFare)
        }
        amount += units * FareEngine.multiplier(at: date, rule: rule, leavesCity: leavesCity)
    }
}
