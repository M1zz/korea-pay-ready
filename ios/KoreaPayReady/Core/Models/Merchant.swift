import CoreLocation
import Foundation

struct Merchant: Codable, Identifiable, Hashable, Sendable {
    enum Source: String, Codable, Sendable {
        case seed
        case user
        case merchantVerified
    }

    let id: String
    let nameKo: String
    let nameEn: String
    let category: String
    let latitude: Double
    let longitude: Double
    let district: String
    let source: Source

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

enum MerchantLoader {
    /// Loads the bundled sample merchants. Replace with the API client in Phase 2.
    static func loadBundled(bundle: Bundle = .main) throws -> [Merchant] {
        guard let url = bundle.url(forResource: "sample-merchants", withExtension: "json") else {
            throw LoaderError.missingResource("sample-merchants.json")
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode([Merchant].self, from: data)
    }
}

enum LoaderError: Error, LocalizedError {
    case missingResource(String)

    var errorDescription: String? {
        switch self {
        case .missingResource(let name): "Missing bundled resource: \(name)"
        }
    }
}
