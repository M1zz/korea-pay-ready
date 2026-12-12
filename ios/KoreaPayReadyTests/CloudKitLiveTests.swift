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

        let fetched = try await cloud.fetch(since: .now.addingTimeInterval(-3600))
        #expect(fetched.contains(report))

        _ = try await CKContainer(identifier: CloudKitReportCloud.containerIdentifier)
            .publicCloudDatabase.deleteRecord(withID: CKRecord.ID(recordName: report.id.uuidString))
    }
}
