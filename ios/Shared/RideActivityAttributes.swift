import ActivityKit
import Foundation

/// Live Activity shown during a taxi ride. Shared by the app (starts it) and the widget extension (draws it).
struct RideActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable, Sendable {
        var distanceMeters: Double
        /// What the meter should show now, from distance and time so far.
        var meterFare: Int
    }

    let startedAt: Date
    let estimateMin: Int
    let estimateMax: Int
}
