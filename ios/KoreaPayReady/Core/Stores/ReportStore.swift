import Foundation
import Observation

/// Where reports are shared between visitors. The app uses CloudKit; tests use a fake.
protocol ReportCloud: Sendable {
    /// Reports created at or after `since`.
    func fetch(since: Date) async throws -> [PaymentReport]
    /// Saves one report. Saving the same report twice must succeed (uploads are retried).
    func upload(_ report: PaymentReport) async throws
}

/// Holds payment reports: everyone's recent reports from the cloud plus this install's own,
/// cached on disk so the map works offline. Reports that could not be uploaded yet
/// (no signal, not signed in to iCloud) wait in a queue and are retried on the next sync.
@MainActor
@Observable
final class ReportStore {
    private(set) var reports: [PaymentReport] = []
    private(set) var pendingIDs: Set<UUID> = []

    enum SubmitResult: Equatable {
        case accepted
        case alreadyReportedToday
    }

    private let cloud: ReportCloud?
    private let fileURL: URL?
    private var isSyncing = false

    init(cloud: ReportCloud? = nil, fileURL: URL? = nil) {
        self.cloud = cloud
        self.fileURL = fileURL
        load()
    }

    func status(for method: PaymentMethod, merchantId: String) -> AcceptanceStatus {
        TrustScorer.status(for: method, merchantId: merchantId, reports: reports)
    }

    func reportCount(for method: PaymentMethod, merchantId: String) -> Int {
        TrustScorer.recentReports(for: method, merchantId: merchantId, reports: reports).count
    }

    /// Records the report locally right away and queues it for upload.
    @discardableResult
    func submit(_ report: PaymentReport) -> SubmitResult {
        guard ReportPolicy.canReport(
            installId: report.installId,
            merchantId: report.merchantId,
            existing: reports,
            now: report.createdAt
        ) else {
            return .alreadyReportedToday
        }
        reports.append(report)
        pendingIDs.insert(report.id)
        save()
        return .accepted
    }

    /// Uploads queued reports, then downloads everyone's reports from the trust window.
    /// A failure leaves the cache and queue as they were; the next sync tries again.
    func sync(now: Date = .now) async {
        guard let cloud, !isSyncing else { return }
        isSyncing = true
        defer { isSyncing = false }

        for report in reports where pendingIDs.contains(report.id) {
            do {
                try await cloud.upload(report)
                pendingIDs.remove(report.id)
            } catch {
                break // Offline or signed out: the rest would fail the same way.
            }
        }

        let since = now.addingTimeInterval(-Double(TrustScorer.windowDays) * 86_400)
        if let fetched = try? await cloud.fetch(since: since) {
            merge(fetched, since: since)
        }
        save()
    }

    /// Adds downloaded reports to the cache by id and drops ones that left the trust window.
    private func merge(_ fetched: [PaymentReport], since: Date) {
        var byID = Dictionary(reports.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        for report in fetched where byID[report.id] == nil {
            byID[report.id] = report
        }
        reports = byID.values
            .filter { $0.createdAt >= since || pendingIDs.contains($0.id) }
            .sorted { $0.createdAt < $1.createdAt }
    }

    // MARK: Disk cache

    private struct Snapshot: Codable {
        var reports: [PaymentReport]
        var pendingIDs: Set<UUID>
    }

    private func load() {
        guard let fileURL,
              let data = try? Data(contentsOf: fileURL),
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data)
        else { return }
        reports = snapshot.reports
        pendingIDs = snapshot.pendingIDs
    }

    private func save() {
        guard let fileURL else { return }
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true
            )
            try JSONEncoder().encode(Snapshot(reports: reports, pendingIDs: pendingIDs))
                .write(to: fileURL, options: .atomic)
        } catch {
            assertionFailure("Could not cache reports: \(error)")
        }
    }

    static var defaultFileURL: URL {
        URL.applicationSupportDirectory.appending(path: "reports.json")
    }

    #if DEBUG
    /// Adds reports from fake installs so the map shows non-"unverified" states during development.
    func addSampleReports(merchantId: String, method: PaymentMethod, outcomes: [PaymentReport.Outcome]) {
        for outcome in outcomes {
            reports.append(PaymentReport(merchantId: merchantId, method: method, outcome: outcome, installId: UUID()))
        }
    }
    #endif
}
