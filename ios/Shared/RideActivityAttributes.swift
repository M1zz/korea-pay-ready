import ActivityKit
import Foundation

/// Live Activity shown during a taxi ride. Shared by the app (starts it) and the widget extension (draws it).
struct RideActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable, Sendable {
        var distanceMeters: Double
    }

    let startedAt: Date
    let estimateMin: Int
    let estimateMax: Int
}
