import SwiftUI

@main
struct KoreaPayReadyApp: App {
    @State private var profileStore = ProfileStore()
    @State private var reportStore = ReportStore()
    @State private var rideLogStore = RideLogStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(profileStore)
                .environment(reportStore)
                .environment(rideLogStore)
        }
    }
}
