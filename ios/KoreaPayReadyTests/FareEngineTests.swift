import Foundation
import Testing
@testable import KoreaPayReady

struct FareEngineTests {
    /// Seoul standard taxi as published on 2023-02-01 (same values as fare-rules.json).
    private let rule = FareRule(
        region: "seoul",
        baseFare: 4800,
        baseDistanceMeters: 1600,
        distanceUnitMeters: 131,
        distanceUnitFare: 100,
        timeUnitSeconds: 30,
        timeUnitFare: 100,
        slowSpeedThresholdKmh: 15.72,
        nightSurcharges: [
            .init(start: "22:00", end: "23:00", multiplier: 1.2),
            .init(start: "23:00", end: "02:00", multiplier: 1.4),
            .init(start: "02:00", end: "04:00", multiplier: 1.2),
        ],
        outOfCitySurcharge: 0.2,
        effectiveFrom: "2023-02-01",
        sourceURL: URL(string: "https://news.seoul.go.kr/traffic/archives/1659")!,
        lastVerified: "2026-12-11"
    )

    /// A time in Seoul on a fixed day.
    private func seoul(_ hour: Int, _ minute: Int = 0) -> Date {
        var components = DateComponents(year: 2026, month: 12, day: 11, hour: hour, minute: minute)
        components.timeZone = FareEngine.seoulTimeZone
        return Calendar(identifier: .gregorian).date(from: components)!
    }

    private func trip(meters: Double, seconds: TimeInterval = 0, at date: Date? = nil, leavesCity: Bool = false) -> FareEngine.Trip {
        FareEngine.Trip(distanceMeters: meters, expectedSeconds: seconds, departure: date ?? seoul(12), leavesCity: leavesCity)
    }

    @Test func shortTripPaysBaseFare() {
        #expect(FareEngine.estimate(trip(meters: 1_000), rule: rule).min == 4_800)
    }

    @Test func everyStartedDistanceUnitCounts() {
        #expect(FareEngine.estimate(trip(meters: 1_600 + 131 * 10), rule: rule).min == 5_800)
        #expect(FareEngine.estimate(trip(meters: 1_601), rule: rule).min == 4_900)
    }

    @Test func maxAddsSlowTrafficTime() {
        // 10 minutes expected, heavy traffic takes 2x: 600 extra seconds = 20 time units.
        let estimate = FareEngine.estimate(trip(meters: 1_000, seconds: 600), rule: rule)
        #expect(estimate.min == 4_800)
        #expect(estimate.max == 6_800)
    }

    @Test(arguments: [
        (21, 59, 1.0), (22, 0, 1.2), (22, 59, 1.2), (23, 0, 1.4),
        (1, 59, 1.4), (2, 0, 1.2), (3, 59, 1.2), (4, 0, 1.0),
    ])
    func nightSurchargeBoundaries(hour: Int, minute: Int, expected: Double) {
        #expect(FareEngine.multiplier(at: seoul(hour, minute), rule: rule, leavesCity: false) == expected)
    }

    @Test func nightFareIsRoundedToHundredWon() {
        // 4,800 x 1.2 = 5,760 -> 5,800 and 4,800 x 1.4 = 6,720 -> 6,700, as on the official table.
        #expect(FareEngine.estimate(trip(meters: 1_000, at: seoul(22, 30)), rule: rule).min == 5_800)
        #expect(FareEngine.estimate(trip(meters: 1_000, at: seoul(23, 30)), rule: rule).min == 6_700)
    }

    @Test func outOfCityStacksWithNightUpToSixtyPercent() {
        #expect(FareEngine.multiplier(at: seoul(12), rule: rule, leavesCity: true) == 1.2)
        #expect(FareEngine.multiplier(at: seoul(23, 30), rule: rule, leavesCity: true) == 1.6)
    }

    @Test func rideIntoTheNightUsesBothRatesForTheRange() {
        // Leaves 21:55, 10 minutes expected: cheapest is the day rate, dearest is the 22:00 rate.
        let estimate = FareEngine.estimate(trip(meters: 1_000, seconds: 600, at: seoul(21, 55)), rule: rule)
        #expect(estimate.min == 4_800)
        #expect(estimate.max == 8_200) // (4,800 + 2,000) x 1.2 = 8,160 -> 8,200
    }

    @Test func bundledRulesDecode() throws {
        let rules = try FareRulesRepository.loadBundled()
        #expect(rules.rule(for: "seoul")?.baseFare == 4_800)
        #expect(rules.complaint.phone == "+82-2-120")
    }
}
