import CloudKit
import Foundation

/// Shares reports through the container's public database: anyone can read without signing in,
/// writing needs an iCloud account. Records hold only the report fields and a random install ID.
/// Schema: ios/CloudKit/schema.ckdb (createdAt must be queryable).
struct CloudKitReportCloud: ReportCloud {
    static let containerIdentifier = "iCloud.com.ysoup.KoreaPayReady"
    static let recordType = "PaymentReport"

    private var database: CKDatabase {
        CKContainer(identifier: Self.containerIdentifier).publicCloudDatabase
    }

    func fetch(since: Date) async throws -> [PaymentReport] {
        let predicate = NSPredicate(format: "createdAt >= %@", since as NSDate)
        let query = CKQuery(recordType: Self.recordType, predicate: predicate)
        var (results, cursor) = try await database.records(
            matching: query, resultsLimit: CKQueryOperation.maximumResults
        )
        var reports = results.compactMap { try? $0.1.get() }.compactMap(Self.report(from:))
        while let next = cursor {
            (results, cursor) = try await database.records(
                continuingMatchFrom: next, resultsLimit: CKQueryOperation.maximumResults
            )
            reports += results.compactMap { try? $0.1.get() }.compactMap(Self.report(from:))
        }
        return reports
    }

    func upload(_ report: PaymentReport) async throws {
        do {
            _ = try await database.save(Self.record(from: report))
        } catch let error as CKError where error.code == .serverRecordChanged {
            // Already saved on an earlier try.
        }
    }

    static func record(from report: PaymentReport) -> CKRecord {
        let record = CKRecord(
            recordType: recordType,
            recordID: CKRecord.ID(recordName: report.id.uuidString)
        )
        record["merchantId"] = report.merchantId
        record["method"] = report.method.rawValue
        record["outcome"] = report.outcome.rawValue
        record["cardBrand"] = report.cardBrand?.rawValue
        record["createdAt"] = report.createdAt
        record["installId"] = report.installId.uuidString
        return record
    }

    static func report(from record: CKRecord) -> PaymentReport? {
        guard let id = UUID(uuidString: record.recordID.recordName),
              let merchantId = record["merchantId"] as? String,
              let method = (record["method"] as? String).flatMap(PaymentMethod.init(rawValue:)),
              let outcome = (record["outcome"] as? String).flatMap(PaymentReport.Outcome.init(rawValue:)),
              let createdAt = record["createdAt"] as? Date,
              let installId = (record["installId"] as? String).flatMap(UUID.init(uuidString:))
        else { return nil }
        return PaymentReport(
            id: id,
            merchantId: merchantId,
            method: method,
            outcome: outcome,
            cardBrand: (record["cardBrand"] as? String).flatMap(CardBrand.init(rawValue:)),
            createdAt: createdAt,
            installId: installId
        )
    }
}
