import Foundation

/// Picks the search suggestions that are in Korea.
///
/// Apple's suggestions carry no country code, only text, and they mix in namesakes abroad
/// ("Gangnam Station" in Los Angeles). The address line names the country, so we read that.
/// The picked place is still checked by its real country code before a ride uses it.
enum KoreaSuggestions {
    /// How Apple Maps writes the country in the languages the app ships in.
    static let countryNames = ["South Korea", "Republic of Korea", "대한민국", "韓国", "大韓民国", "韩国", "大韩民国"]

    static func mentionsKorea(title: String, subtitle: String, locale: Locale = .current) -> Bool {
        var names = countryNames
        if let local = locale.localizedString(forRegionCode: "KR") {
            names.append(local)
        }
        return names.contains { subtitle.localizedCaseInsensitiveContains($0) || title.localizedCaseInsensitiveContains($0) }
    }

    /// Suggestions that name Korea, in their original order.
    /// When none does (a language we do not know), all are kept rather than showing an empty list.
    static func filter<S>(_ suggestions: [S], title: (S) -> String, subtitle: (S) -> String, locale: Locale = .current) -> [S] {
        let inKorea = suggestions.filter { mentionsKorea(title: title($0), subtitle: subtitle($0), locale: locale) }
        return inKorea.isEmpty ? suggestions : inKorea
    }
}
