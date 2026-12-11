import Foundation
import Observation

/// Local-only traveler state. No account, nothing leaves the device.
@MainActor
@Observable
final class ProfileStore {
    private(set) var profile: TravelerProfile
    private(set) var hasOnboarded: Bool
    private(set) var checkedItemIDs: Set<String>
    let installId: UUID

    @ObservationIgnored private let defaults: UserDefaults

    private enum Key {
        static let profile = "profile"
        static let hasOnboarded = "hasOnboarded"
        static let checkedItemIDs = "checkedItemIDs"
        static let installId = "installId"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        if let data = defaults.data(forKey: Key.profile),
           let saved = try? JSONDecoder().decode(TravelerProfile.self, from: data) {
            profile = saved
        } else {
            profile = .empty
        }

        hasOnboarded = defaults.bool(forKey: Key.hasOnboarded)
        checkedItemIDs = Set(defaults.stringArray(forKey: Key.checkedItemIDs) ?? [])

        if let raw = defaults.string(forKey: Key.installId), let id = UUID(uuidString: raw) {
            installId = id
        } else {
            let id = UUID()
            defaults.set(id.uuidString, forKey: Key.installId)
            installId = id
        }
    }

    func save(_ profile: TravelerProfile) {
        self.profile = profile
        hasOnboarded = true
        if let data = try? JSONEncoder().encode(profile) {
            defaults.set(data, forKey: Key.profile)
        }
        defaults.set(true, forKey: Key.hasOnboarded)
    }

    func toggle(itemID: String) {
        if checkedItemIDs.contains(itemID) {
            checkedItemIDs.remove(itemID)
        } else {
            checkedItemIDs.insert(itemID)
        }
        defaults.set(Array(checkedItemIDs), forKey: Key.checkedItemIDs)
    }
}
