import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            PrepareView()
                .tabItem { Label("Prepare", systemImage: "checklist") }

            MapTabView()
                .tabItem { Label("Map", systemImage: "map") }

            TaxiView()
                .tabItem { Label("Taxi", systemImage: "car") }
        }
    }
}

#Preview {
    RootView()
        .environment(ProfileStore(defaults: UserDefaults(suiteName: "preview")!))
        .environment(ReportStore())
        .environment(PlaceDirectory(defaults: UserDefaults(suiteName: "preview")!))
        .environment(RideLogStore(defaults: UserDefaults(suiteName: "preview")!))
        .environment(ExchangeRateStore(defaults: UserDefaults(suiteName: "preview")!))
}
