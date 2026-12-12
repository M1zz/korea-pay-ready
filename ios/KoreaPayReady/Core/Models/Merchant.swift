import CoreLocation
import Foundation

/// A real store, as Apple Maps knows it. See ADR 0004.
struct Merchant: Codable, Identifiable, Hashable, Sendable {
    enum Source: String, Codable, Sendable {
        case seed
        case user
        case merchantVerified
    }

    /// `PlaceID` of the store's coordinate, so a report alone is enough to put the store on the map.
    let id: String
    /// As Apple Maps shows it in the visitor's language. Nil until this iPhone has looked it up.
    var name: String?
    let latitude: Double
    let longitude: Double
    let source: Source

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

extension Merchant {
    init(name: String?, coordinate: CLLocationCoordinate2D) {
        self.init(
            id: PlaceID.make(latitude: coordinate.latitude, longitude: coordinate.longitude),
            name: name, latitude: coordinate.latitude, longitude: coordinate.longitude, source: .user
        )
    }

    /// The store a report points at. Nil for ids that are not places (data from before ADR 0004).
    init?(id: String, name: String? = nil) {
        guard let coordinate = PlaceID.coordinate(from: id) else { return nil }
        self.init(id: id, name: name, latitude: coordinate.latitude, longitude: coordinate.longitude, source: .user)
    }
}

/// Names a store by where it is: `poi:<lat>,<lng>` with five decimals (about one meter).
/// Every visitor who opens the same Apple Maps place gets the same id, with no server and no account.
enum PlaceID {
    private static let prefix = "poi:"

    static func make(latitude: Double, longitude: Double) -> String {
        String(format: "\(prefix)%.5f,%.5f", locale: Locale(identifier: "en_US_POSIX"), latitude, longitude)
    }

    static func coordinate(from id: String) -> (latitude: Double, longitude: Double)? {
        guard id.hasPrefix(prefix) else { return nil }
        let parts = id.dropFirst(prefix.count).split(separator: ",", omittingEmptySubsequences: false)
        guard parts.count == 2,
              let latitude = Double(parts[0]), let longitude = Double(parts[1]),
              (-90...90).contains(latitude), (-180...180).contains(longitude),
              make(latitude: latitude, longitude: longitude) == id
        else { return nil }
        return (latitude, longitude)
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
