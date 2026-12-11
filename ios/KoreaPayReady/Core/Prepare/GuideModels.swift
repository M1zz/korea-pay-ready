import Foundation

/// Text with per-language variants. English is required and is the fallback.
struct LocalizedText: Codable, Hashable, Sendable {
    let en: String
    let zhHans: String?
    let ja: String?
    var ko: String? = nil

    enum CodingKeys: String, CodingKey {
        case en
        case zhHans = "zh-Hans"
        case ja
        case ko
    }

    func resolved(for locale: Locale = .current) -> String {
        switch locale.language.languageCode?.identifier {
        case "zh": zhHans ?? en
        case "ja": ja ?? en
        case "ko": ko ?? en
        default: en
        }
    }
}

struct Guide: Codable, Sendable {
    let version: Int
    let updatedAt: String
    let sections: [GuideSection]
}

struct GuideSection: Codable, Identifiable, Sendable {
    let id: String
    let title: LocalizedText
    let systemImage: String
    let items: [GuideItem]
}

struct GuideItem: Codable, Identifiable, Sendable {
    let id: String
    let title: LocalizedText
    let body: LocalizedText
    let appliesTo: Applicability?
    /// ISO date (yyyy-MM-dd). nil means a human has not verified this item yet.
    let lastVerified: String?
    let sourceURL: URL?
    /// Concrete how-to steps with real examples. Optional; most items have a few.
    var steps: [LocalizedText]?
}

/// nil or empty arrays mean "applies to everyone".
struct Applicability: Codable, Hashable, Sendable {
    let cardBrands: [CardBrand]?
    let os: [PhoneOS]?
    let nationalities: [String]?
}

struct TravelerProfile: Codable, Hashable, Sendable {
    /// ISO 3166-1 alpha-2 region code, e.g. "US".
    var nationality: String?
    var cardBrands: Set<CardBrand>
    var os: PhoneOS

    static let empty = TravelerProfile(nationality: nil, cardBrands: [], os: .iOS)
}
