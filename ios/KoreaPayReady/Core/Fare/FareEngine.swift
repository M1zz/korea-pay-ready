import Foundation

/// Turns a route into a fair fare range. All prices come from a `FareRule`; nothing here is policy.
enum FareEngine {
    struct Trip: Sendable {
        let distanceMeters: Double
        /// Travel time in normal traffic, e.g. from MapKit.
        let expectedSeconds: TimeInterval
        let departure: Date
        /// The ride ends outside the city, so the out-of-city surcharge applies.
        let leavesCity: Bool
    }

    /// Heavy traffic is assumed to take this many times the expected travel time.
    static let heavyTrafficFactor = 2.0
    static let seoulTimeZone = TimeZone(identifier: "Asia/Seoul")!

    static func estimate(_ trip: Trip, rule: FareRule) -> FareEstimate {
        let slowSeconds = trip.expectedSeconds * (heavyTrafficFactor - 1)
        let low = meterFare(distanceMeters: trip.distanceMeters, slowSeconds: 0, rule: rule)
        let high = meterFare(distanceMeters: trip.distanceMeters, slowSeconds: slowSeconds, rule: rule)

        let fastRide = multipliers(from: trip.departure, seconds: trip.expectedSeconds, rule: rule, leavesCity: trip.leavesCity)
        let slowRide = multipliers(from: trip.departure, seconds: trip.expectedSeconds * heavyTrafficFactor, rule: rule, leavesCity: trip.leavesCity)

        var assumptions = [
            String(localized: "Low end: traffic keeps moving the whole way."),
            String(localized: "High end: the ride takes twice as long in slow traffic."),
        ]
        if slowRide.max > 1 {
            assumptions.append(String(localized: "Includes the surcharge for the time of day or for leaving the city."))
        }

        return FareEstimate(
            min: roundedFare(low * fastRide.min),
            max: roundedFare(high * slowRide.max),
            assumptions: assumptions
        )
    }

    /// The meter before surcharges: base fare, then one unit per started distance unit, plus slow-traffic time units.
    static func meterFare(distanceMeters: Double, slowSeconds: TimeInterval, rule: FareRule) -> Double {
        let extraMeters = max(0, distanceMeters - Double(rule.baseDistanceMeters))
        let distanceUnits = (extraMeters / Double(rule.distanceUnitMeters)).rounded(.up)
        let timeUnits = (slowSeconds / Double(rule.timeUnitSeconds)).rounded(.down)
        return Double(rule.baseFare) + distanceUnits * Double(rule.distanceUnitFare) + timeUnits * Double(rule.timeUnitFare)
    }

    /// Night and out-of-city surcharges add up (e.g. 40% + 20% = x1.6).
    static func multiplier(at date: Date, rule: FareRule, leavesCity: Bool) -> Double {
        let minute = minuteOfDay(date)
        let night = rule.nightSurcharges.first { window in
            guard let start = minuteOfDay(window.start), let end = minuteOfDay(window.end) else { return false }
            return start <= end ? (start..<end).contains(minute) : (minute >= start || minute < end)
        }?.multiplier ?? 1
        // Surcharges are whole percentages; round away floating-point noise (1.4 + 0.2 = 1.5999…).
        return ((night + (leavesCity ? rule.outOfCitySurcharge : 0)) * 100).rounded() / 100
    }

    /// Lowest and highest surcharge met during a ride, checked every minute.
    private static func multipliers(from start: Date, seconds: TimeInterval, rule: FareRule, leavesCity: Bool) -> (min: Double, max: Double) {
        let values = stride(from: 0, through: max(seconds, 0), by: 60).map {
            multiplier(at: start.addingTimeInterval($0), rule: rule, leavesCity: leavesCity)
        }
        return (values.min() ?? 1, values.max() ?? 1)
    }

    /// The final fare is rounded at the 10-won digit, i.e. to the nearest 100 won.
    private static func roundedFare(_ fare: Double) -> Int {
        Int((fare / 100).rounded()) * 100
    }

    private static func minuteOfDay(_ date: Date) -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = seoulTimeZone
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    /// "HH:mm" -> minutes since midnight.
    private static func minuteOfDay(_ text: String) -> Int? {
        let parts = text.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2 else { return nil }
        return parts[0] * 60 + parts[1]
    }
}
