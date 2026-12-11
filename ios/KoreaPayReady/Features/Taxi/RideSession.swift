import ActivityKit
import CoreLocation
import Foundation
import Observation

/// A ride in progress: tracks distance with location (only while riding) and keeps the Live Activity current.
@MainActor
@Observable
final class RideSession {
    let startedAt = Date.now
    let estimate: FareEstimate
    private(set) var distanceMeters: Double = 0

    @ObservationIgnored private let locationManager = CLLocationManager()
    @ObservationIgnored private var trackingTask: Task<Void, Never>?
    /// Only the id is kept: `Activity` is not Sendable, so it is looked up where it is used.
    @ObservationIgnored private var activityID: String?
    @ObservationIgnored private var lastSentDistance: Double = 0

    init(estimate: FareEstimate) {
        self.estimate = estimate
    }

    func start() {
        locationManager.requestWhenInUseAuthorization()
        startLiveActivity()
        trackingTask = Task { [weak self] in
            var previous: CLLocation?
            do {
                for try await update in CLLocationUpdate.liveUpdates(.automotiveNavigation) {
                    guard let self, let location = update.location else { continue }
                    if let previous, location.horizontalAccuracy < 50 {
                        self.distanceMeters += location.distance(from: previous)
                    }
                    previous = location
                    await self.updateLiveActivityIfNeeded()
                }
            } catch {
                // Location stopped (e.g. permission denied). The ride still works without distance.
            }
        }
    }

    func stop() async {
        trackingTask?.cancel()
        trackingTask = nil
        if let activityID {
            await Self.endActivity(id: activityID)
        }
        activityID = nil
    }

    private func startLiveActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attributes = RideActivityAttributes(startedAt: startedAt, estimateMin: estimate.min, estimateMax: estimate.max)
        activityID = try? Activity.request(
            attributes: attributes,
            content: .init(state: .init(distanceMeters: 0), staleDate: nil)
        ).id
    }

    /// Updates every 100 m to keep Live Activity updates within budget.
    private func updateLiveActivityIfNeeded() async {
        guard let activityID, distanceMeters - lastSentDistance >= 100 else { return }
        lastSentDistance = distanceMeters
        await Self.updateActivity(id: activityID, distanceMeters: distanceMeters)
    }

    private nonisolated static func activity(id: String) -> Activity<RideActivityAttributes>? {
        Activity<RideActivityAttributes>.activities.first { $0.id == id }
    }

    private nonisolated static func updateActivity(id: String, distanceMeters: Double) async {
        await activity(id: id)?.update(.init(state: .init(distanceMeters: distanceMeters), staleDate: nil))
    }

    private nonisolated static func endActivity(id: String) async {
        await activity(id: id)?.end(nil, dismissalPolicy: .immediate)
    }
}
