import SwiftUI

@main
struct KoreaPayReadyApp: App {
    @State private var profileStore = ProfileStore()
    @State private var reportStore = ReportStore(cloud: CloudKitReportCloud(), fileURL: ReportStore.defaultFileURL)
    @State private var placeDirectory = PlaceDirectory()
    @State private var rideLogStore = RideLogStore()
    @State private var exchangeRateStore = ExchangeRateStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(profileStore)
                .environment(reportStore)
                .environment(placeDirectory)
                .environment(rideLogStore)
                .environment(exchangeRateStore)
                .task { await TipJar.shared.start() }
                .onChange(of: scenePhase) { _, phase in
                    // Send queued reports and pick up new ones whenever the app comes back.
                    if phase == .active { Task { await reportStore.sync() } }
                }
        }
    }
}
