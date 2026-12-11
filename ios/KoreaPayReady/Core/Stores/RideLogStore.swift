import Foundation
import Observation

/// Taxi rides the visitor logged. Kept on device only.
@MainActor
@Observable
final class RideLogStore {
    private(set) var rides: [RideLog]

    @ObservationIgnored private let defaults: UserDefaults
    private static let key = "rideLogs"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        rides = defaults.data(forKey: Self.key)
            .flatMap { try? JSONDecoder().decode([RideLog].self, from: $0) } ?? []
    }

    func save(_ ride: RideLog) {
        rides.removeAll { $0.id == ride.id }
        rides.insert(ride, at: 0)
        if let data = try? JSONEncoder().encode(rides) {
            defaults.set(data, forKey: Self.key)
        }
    }
}

extension RideLog {
    /// The fare was well above the fair range: 20% or more over the high end.
    var looksOvercharged: Bool {
        guard let actualFare else { return false }
        return Double(actualFare) >= Double(estimate.max) * 1.2
    }
}
