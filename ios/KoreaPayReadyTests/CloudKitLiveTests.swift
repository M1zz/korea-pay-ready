import CloudKit
import Foundation
import Testing
@testable import KoreaPayReady

/// Talks to the real CloudKit development database, so it runs only when asked:
/// `TEST_RUNNER_CLOUDKIT_LIVE=1 xcodebuild test ... -only-testing KoreaPayReadyTests/CloudKitLiveTests`
@Suite(.enabled(if: ProcessInfo.processInfo.environment["CLOUDKIT_LIVE"] == "1"))
struct CloudKitLiveTests {
    @Test func uploadedReportComesBackFromTheQuery() async throws {
        let cloud = CloudKitReportCloud()
        let report = PaymentReport(
            merchantId: "live-test", method: .applePay, outcome: .worked,
            cardBrand: .visa, installId: UUID()
        )
        try await cloud.upload(report)
        try await cloud.upload(report) // A retried upload must not fail.

        // The query index catches up a little after the save; CloudKit keeps dates to the millisecond.
        var found: PaymentReport?
        for _ in 0..<15 where found == nil {
            found = try await cloud.fetch(since: .now.addingTimeInterval(-3600)).first { $0.id == report.id }
            if found == nil { try await Task.sleep(for: .seconds(2)) }
        }
        #expect(found?.merchantId == report.merchantId)
        #expect(found?.method == .applePay)
        #expect(found?.outcome == .worked)
        #expect(found?.cardBrand == .visa)
        #expect(found?.installId == report.installId)
        #expect(abs((found?.createdAt ?? .distantPast).timeIntervalSince(report.createdAt)) < 0.01)

        _ = try await CKContainer(identifier: CloudKitReportCloud.containerIdentifier)
            .publicCloudDatabase.deleteRecord(withID: CKRecord.ID(recordName: report.id.uuidString))
    }
}
