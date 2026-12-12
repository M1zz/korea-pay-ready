import Foundation
import MapKit
import Observation

/// Store names this iPhone has seen, kept so reported stores still have a name offline.
/// Reports carry no name: each visitor gets it from Apple Maps in their own language.
@MainActor
@Observable
final class PlaceDirectory {
    private(set) var names: [String: String]
    private let defaults: UserDefaults
    private static let key = "placeNames"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        names = defaults.dictionary(forKey: Self.key) as? [String: String] ?? [:]
    }

    func name(for id: String) -> String? { names[id] }

    func remember(_ name: String, for id: String) {
        guard names[id] != name else { return }
        names[id] = name
        defaults.set(names, forKey: Self.key)
    }

    /// The stores the reports are about, in first-reported order.
    func places(in reports: [PaymentReport]) -> [Merchant] {
        var seen = Set<String>()
        return reports.compactMap { report in
            guard seen.insert(report.merchantId).inserted else { return nil }
            return Merchant(id: report.merchantId, name: names[report.merchantId])
        }
    }

    /// Asks Apple Maps which store sits exactly at this merchant's coordinate. Needs a connection.
    func lookUpName(for merchant: Merchant) async -> String? {
        if let known = names[merchant.id] { return known }
        let request = MKLocalPointsOfInterestRequest(center: merchant.coordinate, radius: 30)
        guard let items = try? await MKLocalSearch(request: request).start().mapItems,
              let match = items.first(where: { Merchant(name: nil, coordinate: $0.placemark.coordinate).id == merchant.id }),
              let name = match.name
        else { return nil }
        remember(name, for: merchant.id)
        return name
    }
}
