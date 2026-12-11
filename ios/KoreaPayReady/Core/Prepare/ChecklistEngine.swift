import Foundation

/// Picks the guide items that matter for a given traveler.
enum ChecklistEngine {
    static func applies(_ item: GuideItem, to profile: TravelerProfile) -> Bool {
        guard let rule = item.appliesTo else { return true }

        if let brands = rule.cardBrands, !brands.isEmpty, profile.cardBrands.isDisjoint(with: brands) {
            return false
        }
        if let systems = rule.os, !systems.isEmpty, !systems.contains(profile.os) {
            return false
        }
        if let nationalities = rule.nationalities, !nationalities.isEmpty {
            guard let nationality = profile.nationality, nationalities.contains(nationality) else {
                return false
            }
        }
        return true
    }

    /// Sections filtered for the profile. Sections with no matching items are dropped.
    static func sections(for guide: Guide, profile: TravelerProfile) -> [GuideSection] {
        guide.sections.compactMap { section in
            let items = section.items.filter { applies($0, to: profile) }
            guard !items.isEmpty else { return nil }
            return GuideSection(id: section.id, title: section.title, systemImage: section.systemImage, items: items)
        }
    }
}

enum GuideRepository {
    static func decode(_ data: Data) throws -> Guide {
        try JSONDecoder().decode(Guide.self, from: data)
    }

    /// Loads the guide bundled with the app.
    /// TODO(Phase 1): fetch a remote copy and replace the bundled one when `version` is newer.
    static func loadBundled(bundle: Bundle = .main) throws -> Guide {
        guard let url = bundle.url(forResource: "guide", withExtension: "json") else {
            throw LoaderError.missingResource("guide.json")
        }
        return try decode(Data(contentsOf: url))
    }
}
