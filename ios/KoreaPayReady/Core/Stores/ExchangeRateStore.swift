import Foundation
import Observation

/// Won to the visitor's home currency, from the European Central Bank's reference rates (via Frankfurter).
/// Only the currency code is sent. The last rate is kept so it works offline.
@MainActor
@Observable
final class ExchangeRateStore {
    struct Rate: Codable, Equatable {
        let currency: String
        /// Home currency per 1 won.
        let perWon: Double
        /// ECB reference date, yyyy-MM-dd.
        let date: String
    }

    /// nil when the visitor's currency is won or unknown.
    let currency: String?
    private(set) var rate: Rate?

    @ObservationIgnored private let defaults: UserDefaults
    private static let key = "exchangeRate"

    init(defaults: UserDefaults = .standard, locale: Locale = .current) {
        self.defaults = defaults
        let code = locale.currency?.identifier
        currency = code == "KRW" ? nil : code
        let cached = defaults.data(forKey: Self.key).flatMap { try? JSONDecoder().decode(Rate.self, from: $0) }
        rate = cached?.currency == currency ? cached : nil
    }

    func refresh() async {
        guard let currency,
              let url = URL(string: "https://api.frankfurter.dev/v1/latest?base=KRW&symbols=\(currency)") else { return }
        struct Response: Decodable {
            let date: String
            let rates: [String: Double]
        }
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let response = try? JSONDecoder().decode(Response.self, from: data),
              let perWon = response.rates[currency] else { return } // keep the cached rate
        let fresh = Rate(currency: currency, perWon: perWon, date: response.date)
        rate = fresh
        defaults.set(try? JSONEncoder().encode(fresh), forKey: Self.key)
    }

    /// "≈ US$6.60–7.20", or nil without a rate.
    func approximate(_ estimate: FareEstimate) -> String? {
        guard let rate else { return nil }
        let style = FloatingPointFormatStyle<Double>.Currency(code: rate.currency).precision(.fractionLength(0...2))
        let low = (Double(estimate.min) * rate.perWon).formatted(style)
        let high = (Double(estimate.max) * rate.perWon).formatted(style)
        return "≈ \(low) – \(high)"
    }
}
