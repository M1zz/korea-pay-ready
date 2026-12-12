import Foundation
import Testing
@testable import KoreaPayReady

/// In-memory stand-in for the public database.
private actor FakeCloud: ReportCloud {
    var stored: [UUID: PaymentReport] = [:]
    var isOnline = true

    func setOnline(_ online: Bool) { isOnline = online }
    func put(_ report: PaymentReport) { stored[report.id] = report }

    func fetch(since: Date) async throws -> [PaymentReport] {
        guard isOnline else { throw URLError(.notConnectedToInternet) }
        return stored.values.filter { $0.createdAt >= since }
    }

    func upload(_ report: PaymentReport) async throws {
        guard isOnline else { throw URLError(.notConnectedToInternet) }
        stored[report.id] = report
    }
}

@MainActor
struct ReportStoreTests {
    private let me = UUID()

    private func tempFile() -> URL {
        FileManager.default.temporaryDirectory.appending(path: "reports-\(UUID().uuidString).json")
    }

    private func report(_ merchant: String = "m1", by install: UUID? = nil, daysAgo: Double = 0) -> PaymentReport {
        PaymentReport(
            merchantId: merchant, method: .foreignCard, outcome: .worked,
            createdAt: .now.addingTimeInterval(-daysAgo * 86_400), installId: install ?? UUID()
        )
    }

    @Test func submittedReportIsUploadedOnSync() async {
        let cloud = FakeCloud()
        let store = ReportStore(cloud: cloud)
        let mine = report(by: me)
        #expect(store.submit(mine) == .accepted)
        #expect(store.pendingIDs == [mine.id])

        await store.sync()
        #expect(store.pendingIDs.isEmpty)
        #expect(await cloud.stored[mine.id] != nil)
    }

    @Test func offlineReportStaysQueuedUntilTheNextSync() async {
        let cloud = FakeCloud()
        await cloud.setOnline(false)
        let store = ReportStore(cloud: cloud)
        let mine = report(by: me)
        store.submit(mine)

        await store.sync()
        #expect(store.pendingIDs == [mine.id])
        #expect(store.reports.map(\.id) == [mine.id], "still counted on this phone")

        await cloud.setOnline(true)
        await store.sync()
        #expect(store.pendingIDs.isEmpty)
    }

    @Test func syncAddsOtherVisitorsReportsOnceAndDropsOldOnes() async {
        let cloud = FakeCloud()
        let recent = report(daysAgo: 2)
        await cloud.put(recent)
        await cloud.put(report(daysAgo: 40))
        let store = ReportStore(cloud: cloud)

        await store.sync()
        await store.sync()
        #expect(store.reports.map(\.id) == [recent.id])
    }

    @Test func cacheSurvivesRelaunchWithoutSignal() async {
        let file = tempFile()
        let cloud = FakeCloud()
        let other = report(by: UUID())
        await cloud.put(other)

        let first = ReportStore(cloud: cloud, fileURL: file)
        await first.sync()
        await cloud.setOnline(false)
        let mine = report("m2", by: me)
        first.submit(mine)

        let relaunched = ReportStore(cloud: cloud, fileURL: file)
        #expect(Set(relaunched.reports.map(\.id)) == [other.id, mine.id])
        #expect(relaunched.pendingIDs == [mine.id])
    }

    @Test func oneReportPerStorePerDayStillApplies() {
        let store = ReportStore()
        #expect(store.submit(report(by: me)) == .accepted)
        #expect(store.submit(report(by: me)) == .alreadyReportedToday)
    }
}
