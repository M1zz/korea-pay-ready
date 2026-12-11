import Foundation
import Testing
@testable import KoreaPayReady

struct TrustScorerTests {
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func report(
        _ outcome: PaymentReport.Outcome,
        daysAgo: Double = 1,
        method: PaymentMethod = .foreignCard,
        merchantId: String = "m1"
    ) -> PaymentReport {
        PaymentReport(
            merchantId: merchantId,
            method: method,
            outcome: outcome,
            createdAt: now.addingTimeInterval(-daysAgo * 86_400),
            installId: UUID()
        )
    }

    private func status(_ reports: [PaymentReport]) -> AcceptanceStatus {
        TrustScorer.status(for: .foreignCard, merchantId: "m1", reports: reports, now: now)
    }

    @Test func fewerThanThreeReportsIsUnverified() {
        #expect(status([report(.worked), report(.worked)]) == .unverified)
    }

    @Test func eightyPercentSuccessWorks() {
        let reports = [report(.worked), report(.worked), report(.worked), report(.worked), report(.failed)]
        #expect(status(reports) == .works)
    }

    @Test func thirtyPercentOrLessFails() {
        let reports = [report(.worked), report(.failed), report(.failed), report(.failed)]
        #expect(status(reports) == .fails)
    }

    @Test func inBetweenIsMixed() {
        let reports = [report(.worked), report(.worked), report(.failed), report(.failed)]
        #expect(status(reports) == .mixed)
    }

    @Test func reportsOlderThanThirtyDaysAreIgnored() {
        let reports = [report(.worked, daysAgo: 31), report(.worked, daysAgo: 40), report(.worked, daysAgo: 35)]
        #expect(status(reports) == .unverified)
    }

    @Test func otherMethodsAndMerchantsAreIgnored() {
        let reports = [
            report(.worked, method: .applePay),
            report(.worked, merchantId: "m2"),
            report(.worked),
        ]
        #expect(status(reports) == .unverified)
    }
}

struct ReportPolicyTests {
    @Test func secondReportSameKoreanDayIsBlocked() throws {
        let install = UUID()
        // 2026-12-10 10:00 KST
        let morning = try #require(ISO8601DateFormatter().date(from: "2026-12-10T01:00:00Z"))
        let evening = morning.addingTimeInterval(10 * 3600)
        let existing = [PaymentReport(merchantId: "m1", method: .foreignCard, outcome: .worked, createdAt: morning, installId: install)]

        #expect(!ReportPolicy.canReport(installId: install, merchantId: "m1", existing: existing, now: evening))
    }

    @Test func nextKoreanDayIsAllowed() throws {
        let install = UUID()
        // 2026-12-10 23:00 KST, then 2026-12-11 01:00 KST
        let lateNight = try #require(ISO8601DateFormatter().date(from: "2026-12-10T14:00:00Z"))
        let nextDay = lateNight.addingTimeInterval(2 * 3600)
        let existing = [PaymentReport(merchantId: "m1", method: .foreignCard, outcome: .worked, createdAt: lateNight, installId: install)]

        #expect(ReportPolicy.canReport(installId: install, merchantId: "m1", existing: existing, now: nextDay))
    }

    @Test func otherMerchantIsAllowed() {
        let install = UUID()
        let existing = [PaymentReport(merchantId: "m1", method: .foreignCard, outcome: .worked, installId: install)]

        #expect(ReportPolicy.canReport(installId: install, merchantId: "m2", existing: existing))
    }
}
