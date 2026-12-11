import SwiftUI

/// Placeholder for the store's payment guide. Phase 3 shows accepted methods and the one-tap report.
struct ClipRootView: View {
    let merchantId: String?

    var body: some View {
        ContentUnavailableView {
            Label("Pay Ready", systemImage: "creditcard")
        } description: {
            if let merchantId {
                Text("Store \(merchantId)")
            } else {
                Text("Scan a Pay Ready sticker to see how you can pay here.")
            }
        }
    }
}

#Preview {
    ClipRootView(merchantId: "sample-1")
}
