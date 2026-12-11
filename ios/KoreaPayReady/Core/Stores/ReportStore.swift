import Foundation
import Observation

/// Holds payment reports in memory.
/// TODO(Phase 2): persist with SwiftData, queue offline reports, and sync with the Worker API.
@MainActor
@Observable
final class ReportStore {
    private(set) var reports: [PaymentReport] = []

    enum SubmitResult: Equatable {
        case accepted
        case alreadyReportedToday
    }

    func status(for method: PaymentMethod, merchantId: String) -> AcceptanceStatus {
        TrustScorer.status(for: method, merchantId: merchantId, reports: reports)
    }

    func reportCount(for method: PaymentMethod, merchantId: String) -> Int {
        TrustScorer.recentReports(for: method, merchantId: merchantId, reports: reports).count
    }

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
        return .accepted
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
