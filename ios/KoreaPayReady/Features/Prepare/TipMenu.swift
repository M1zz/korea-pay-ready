import StoreKit
import SwiftUI

/// Tip jar: three consumables, smallest first. They unlock nothing.
/// App Store purchase only — no account, no server, nothing stored about the buyer.
@MainActor
final class TipJar: ObservableObject {
    static let shared = TipJar()
    static let productIDs = ["small", "medium", "large"].map { "com.ysoup.KoreaPayReady.tip.\($0)" }

    @Published private(set) var products: [Product] = []
    @Published private(set) var thanked = false
    private var updates: Task<Void, Never>?

    /// Once at launch: load the products, and finish tips that were approved later or left open.
    func start() async {
        if updates == nil {
            updates = Task { for await result in Transaction.updates { await finish(result) } }
            for await result in Transaction.unfinished { await finish(result) }
        }
        if products.isEmpty {
            products = ((try? await Product.products(for: Self.productIDs)) ?? []).sorted { $0.price < $1.price }
        }
    }

    func send(_ product: Product) async {
        if case .success(let result) = try? await product.purchase() { await finish(result) }
    }

    private func finish(_ result: VerificationResult<StoreKit.Transaction>) async {
        guard case .verified(let tip) = result, Self.productIDs.contains(tip.productID) else { return }
        if tip.revocationDate == nil { thanked = true }
        await tip.finish()
    }
}

/// One row at the end of the checklist; tapping it opens the three amounts. Hidden when nothing is on sale.
struct TipMenu: View {
    @ObservedObject private var tips = TipJar.shared

    var body: some View {
        if !tips.products.isEmpty {
            Section {
                Menu {
                    ForEach(tips.products) { product in
                        Button { Task { await tips.send(product) } } label: {
                            Text(verbatim: "\(product.displayName) · \(product.displayPrice)")
                        }
                    }
                } label: {
                    Label(tips.thanked ? "Thank you for the tip" : "Tip the Developer", systemImage: "heart")
                }
            }
        }
    }
}
