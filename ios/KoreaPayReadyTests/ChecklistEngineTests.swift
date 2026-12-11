import Foundation
import Testing
@testable import KoreaPayReady

struct ChecklistEngineTests {
    private func item(_ id: String, appliesTo: Applicability? = nil) -> GuideItem {
        GuideItem(
            id: id,
            title: LocalizedText(en: id, zhHans: nil, ja: nil),
            body: LocalizedText(en: "", zhHans: nil, ja: nil),
            appliesTo: appliesTo,
            lastVerified: nil,
            sourceURL: nil
        )
    }

    private let visaUser = TravelerProfile(nationality: "US", cardBrands: [.visa], os: .iOS)

    @Test func itemWithoutRuleAppliesToEveryone() {
        #expect(ChecklistEngine.applies(item("a"), to: visaUser))
        #expect(ChecklistEngine.applies(item("a"), to: .empty))
    }

    @Test func cardBrandRuleRequiresOverlap() {
        let unionPayOnly = item("u", appliesTo: Applicability(cardBrands: [.unionPay], os: nil, nationalities: nil))
        #expect(!ChecklistEngine.applies(unionPayOnly, to: visaUser))

        let unionPayUser = TravelerProfile(nationality: "CN", cardBrands: [.unionPay, .visa], os: .iOS)
        #expect(ChecklistEngine.applies(unionPayOnly, to: unionPayUser))
    }

    @Test func osRuleFiltersOtherPlatforms() {
        let androidOnly = item("a", appliesTo: Applicability(cardBrands: nil, os: [.android], nationalities: nil))
        #expect(!ChecklistEngine.applies(androidOnly, to: visaUser))
    }

    @Test func nationalityRuleNeedsAKnownNationality() {
        let japanOnly = item("j", appliesTo: Applicability(cardBrands: nil, os: nil, nationalities: ["JP"]))
        #expect(!ChecklistEngine.applies(japanOnly, to: visaUser))
        #expect(!ChecklistEngine.applies(japanOnly, to: .empty))

        let japaneseUser = TravelerProfile(nationality: "JP", cardBrands: [.jcb], os: .iOS)
        #expect(ChecklistEngine.applies(japanOnly, to: japaneseUser))
    }

    @Test func emptySectionsAreDropped() {
        let guide = Guide(
            version: 1,
            updatedAt: "2026-12-10",
            sections: [
                GuideSection(id: "s1", title: LocalizedText(en: "S1", zhHans: nil, ja: nil), systemImage: "star", items: [item("a")]),
                GuideSection(
                    id: "s2",
                    title: LocalizedText(en: "S2", zhHans: nil, ja: nil),
                    systemImage: "star",
                    items: [item("u", appliesTo: Applicability(cardBrands: [.unionPay], os: nil, nationalities: nil))]
                ),
            ]
        )
        let sections = ChecklistEngine.sections(for: guide, profile: visaUser)
        #expect(sections.map(\.id) == ["s1"])
    }

    @Test func bundledGuideDecodes() throws {
        let bundle = Bundle(for: BundleToken.self)
        let url = try #require(
            Bundle.main.url(forResource: "guide", withExtension: "json")
                ?? bundle.url(forResource: "guide", withExtension: "json")
        )
        let guide = try GuideRepository.decode(Data(contentsOf: url))
        #expect(!guide.sections.isEmpty)
    }

    @Test func localizedTextFallsBackToEnglish() {
        let text = LocalizedText(en: "Hello", zhHans: "你好", ja: nil)
        #expect(text.resolved(for: Locale(identifier: "zh-Hans")) == "你好")
        #expect(text.resolved(for: Locale(identifier: "ja")) == "Hello")
        #expect(text.resolved(for: Locale(identifier: "fr")) == "Hello")
        #expect(text.resolved(for: Locale(identifier: "ko")) == "Hello")
        let korean = LocalizedText(en: "Hello", zhHans: nil, ja: nil, ko: "안녕하세요")
        #expect(korean.resolved(for: Locale(identifier: "ko_KR")) == "안녕하세요")
    }
}

private final class BundleToken {}
