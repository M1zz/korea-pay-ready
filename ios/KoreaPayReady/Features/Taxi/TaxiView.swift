import SwiftUI

/// Placeholder for Fair Fare (Phase 4).
struct TaxiView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Label("Fair Fare is coming", systemImage: "car")
            } description: {
                Text("See a fair price range before you ride a taxi in Seoul.")
            }
            .navigationTitle("Taxi")
        }
    }
}

#Preview {
    TaxiView()
}
