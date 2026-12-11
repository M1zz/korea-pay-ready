import SwiftUI

/// App Clip opened from a Merchant Kit sticker QR (Phase 3).
@main
struct KoreaPayReadyClipApp: App {
    @State private var merchantId: String?

    var body: some Scene {
        WindowGroup {
            ClipRootView(merchantId: merchantId)
                .onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { activity in
                    merchantId = activity.webpageURL.flatMap(ClipURL.merchantId(from:))
                }
        }
    }
}

/// Reads the merchant id from a sticker URL such as `https://<domain>/m?id=<merchantId>`.
/// The final URL shape is decided in Phase 3 together with the Merchant Kit web.
enum ClipURL {
    static func merchantId(from url: URL) -> String? {
        URLComponents(url: url, resolvingAgainstBaseURL: false)?
            .queryItems?
            .first { $0.name == "id" }?
            .value
    }
}
