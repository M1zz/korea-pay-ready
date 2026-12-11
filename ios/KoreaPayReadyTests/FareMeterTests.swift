import Foundation
import Testing
@testable import KoreaPayReady

struct FareMeterTests {
    private let rule = FareRule(
        region: "seoul", baseFare: 4800, baseDistanceMeters: 1600,
        distanceUnitMeters: 131, distanceUnitFare: 100,
        timeUnitSeconds: 30, timeUnitFare: 100, slowSpeedThresholdKmh: 15.72,
        nightSurcharges: [
            .init(start: "22:00", end: "23:00", multiplier: 1.2),
            .init(start: "23:00", end: "02:00", multiplier: 1.4),
            .init(start: "02:00", end: "04:00", multiplier: 1.2),
        ],
        outOfCitySurcharge: 0.2, effectiveFrom: "2023-02-01",
        sourceURL: URL(string: "https://news.seoul.go.kr/traffic/archives/1659")!,
        lastVerified: "2026-12-11"
    )

    private func seoul(_ hour: Int, _ minute: Int = 0) -> Date {
        var components = DateComponents(year: 2026, month: 12, day: 11, hour: hour, minute: minute)
        components.timeZone = FareEngine.seoulTimeZone
        return Calendar(identifier: .gregorian).date(from: components)!
    }

    @Test func startsAtBaseFare() {
        #expect(FareMeter(rule: rule, start: seoul(12)).fare == 4_800)
        #expect(FareMeter(rule: rule, start: seoul(23, 30)).fare == 6_700)
    }

    @Test func fastDrivingIsChargedByDistanceAfterTheBase() {
        var meter = FareMeter(rule: rule, start: seoul(12))
        // 2,910 m in 3 minutes (58 km/h): 1,310 m past the base = 10 units.
        meter.record(meters: 2_910, seconds: 180, at: seoul(12, 5))
        #expect(meter.fare == 5_800)
        #expect(meter.distanceMeters == 2_910)
    }

    @Test func slowTrafficIsChargedByTime() {
        var meter = FareMeter(rule: rule, start: seoul(12))
        // 300 m in 5 minutes (3.6 km/h): 10 time units, distance still inside the base.
        meter.record(meters: 300, seconds: 300, at: seoul(12, 5))
        #expect(meter.fare == 5_800)
    }

    @Test func distanceInsideTheBaseIsNotChargedTwice() {
        var meter = FareMeter(rule: rule, start: seoul(12))
        meter.record(meters: 1_000, seconds: 60, at: seoul(12, 5))
        meter.record(meters: 600, seconds: 36, at: seoul(12, 5))
        #expect(meter.fare == 4_800)
        meter.record(meters: 131, seconds: 8, at: seoul(12, 5))
        #expect(meter.fare == 4_900)
    }

    @Test func eachSegmentUsesTheSurchargeOfItsOwnTime() {
        var meter = FareMeter(rule: rule, start: seoul(21, 50))
        meter.record(meters: 1_600, seconds: 120, at: seoul(21, 52)) // still day, inside base
        meter.record(meters: 1_310, seconds: 120, at: seoul(22, 1))  // 10 units at +20%
        #expect(meter.fare == 6_000) // 4,800 + 1,000 x 1.2
    }

    @Test func leavingTheCityAddsItsSurcharge() {
        var meter = FareMeter(rule: rule, start: seoul(12), leavesCity: true)
        #expect(meter.fare == 5_800) // 4,800 x 1.2 = 5,760
        meter.record(meters: 0, seconds: 0, at: seoul(12, 5))
        #expect(meter.fare == 5_800)
    }
}
