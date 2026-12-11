import Foundation

/// Turns raw reports into an AcceptanceStatus.
/// Keep these rules identical to the backend implementation (see CLAUDE.md).
enum TrustScorer {
    static let minimumReports = 3
    static let windowDays = 30
    static let worksThreshold = 0.8
    static let failsThreshold = 0.3

    static func status(
        for method: PaymentMethod,
        merchantId: String,
        reports: [PaymentReport],
        now: Date = .now
    ) -> AcceptanceStatus {
        let relevant = recentReports(for: method, merchantId: merchantId, reports: reports, now: now)
        guard relevant.count >= minimumReports else { return .unverified }

        let worked = relevant.filter { $0.outcome == .worked }.count
        let successRate = Double(worked) / Double(relevant.count)

        if successRate >= worksThreshold { return .works }
        if successRate <= failsThreshold { return .fails }
        return .mixed
    }

    static func recentReports(
        for method: PaymentMethod,
        merchantId: String,
        reports: [PaymentReport],
        now: Date = .now
    ) -> [PaymentReport] {
        let cutoff = now.addingTimeInterval(-Double(windowDays) * 86_400)
        return reports.filter {
            $0.merchantId == merchantId
                && $0.method == method
                && $0.createdAt >= cutoff
                && $0.createdAt <= now
        }
    }
}

/// Anti-spam rule: one report per install per merchant per day (Korea time).
enum ReportPolicy {
    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Seoul") ?? .current
        return calendar
    }

    static func canReport(
        installId: UUID,
        merchantId: String,
        existing: [PaymentReport],
        now: Date = .now
    ) -> Bool {
        !existing.contains {
            $0.installId == installId
                && $0.merchantId == merchantId
                && calendar.isDate($0.createdAt, inSameDayAs: now)
        }
    }
}
