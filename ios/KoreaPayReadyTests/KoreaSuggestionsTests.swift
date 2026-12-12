import Foundation
import Testing
@testable import KoreaPayReady

struct KoreaSuggestionsTests {
    private let english = Locale(identifier: "en_KR")

    // Rows as Apple Maps returned them on a phone in Seoul.
    private let rows: [(title: String, subtitle: String)] = [
        ("Gangnam Station", "3785 Wilshire Blvd, Unit 217, Los Angeles, CA  90010, United States"),
        ("Gangnam Station", "396 Gangnam-daero, Gangnam-gu, Seoul 06620, South Korea"),
        ("Gangnam Station Real Estate", "06608 대한민국 서울특별시 서초구 서운로 207 1층 106호"),
        ("Flock Gangnam Station", "917 SW Alder St, Portland, OR  97205, United States"),
        ("대한민국 서울특별시 강남구", ""),
    ]

    @Test func namesakesAbroadAreDropped() {
        let kept = KoreaSuggestions.filter(rows, title: \.title, subtitle: \.subtitle, locale: english)
        #expect(kept.map(\.subtitle) == [
            "396 Gangnam-daero, Gangnam-gu, Seoul 06620, South Korea",
            "06608 대한민국 서울특별시 서초구 서운로 207 1층 106호",
            "",
        ])
    }

    @Test func theCountryIsReadInTheVisitorsLanguage() {
        #expect(KoreaSuggestions.mentionsKorea(title: "ソウル駅", subtitle: "韓国ソウル特別市中区", locale: Locale(identifier: "ja_JP")))
        #expect(KoreaSuggestions.mentionsKorea(title: "Gare de Séoul", subtitle: "Séoul, Corée du Sud", locale: Locale(identifier: "fr_FR")))
        #expect(!KoreaSuggestions.mentionsKorea(title: "Seoul Station", subtitle: "Aurora, CO  80014, United States", locale: english))
    }

    @Test func nothingRecognisedKeepsEverything() {
        let unknown = [(title: "Hongdae Mart 24Hr", subtitle: "1 Sinchon-ro")]
        #expect(KoreaSuggestions.filter(unknown, title: \.title, subtitle: \.subtitle, locale: english).count == 1)
    }
}
