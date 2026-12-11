import ActivityKit
import CoreLocation
import Foundation
import Observation

/// A ride in progress. Location is used only between start and stop, to run a `FareMeter`
/// and keep the Live Activity current.
@MainActor
@Observable
final class RideSession {
    let startedAt = Date.now
    let estimate: FareEstimate
    private(set) var meter: FareMeter

    @ObservationIgnored private let locationManager = CLLocationManager()
    @ObservationIgnored private var trackingTask: Task<Void, Never>?
    /// Only the id is kept: `Activity` is not Sendable, so it is looked up where it is used.
    @ObservationIgnored private var activityID: String?
    @ObservationIgnored private var lastSent: RideActivityAttributes.ContentState?

    /// GPS jumps faster than this are ignored.
    private static let maxPlausibleSpeed: CLLocationSpeed = 200 / 3.6

    init(estimate: FareEstimate, rule: FareRule, leavesCity: Bool) {
        self.estimate = estimate
        meter = FareMeter(rule: rule, start: startedAt, leavesCity: leavesCity)
    }

    func start() {
        locationManager.requestWhenInUseAuthorization()
        startLiveActivity()
        trackingTask = Task { [weak self] in
            var previous: CLLocation?
            do {
                for try await update in CLLocationUpdate.liveUpdates(.automotiveNavigation) {
                    guard let self, let location = update.location, location.horizontalAccuracy < 50 else { continue }
                    if let previous {
                        let meters = location.distance(from: previous)
                        let seconds = location.timestamp.timeIntervalSince(previous.timestamp)
                        guard seconds > 0, meters / seconds < Self.maxPlausibleSpeed else { continue }
                        self.meter.record(meters: meters, seconds: seconds, at: location.timestamp)
                        await self.updateLiveActivityIfNeeded()
                    }
                    previous = location
                }
            } catch {
                // Location stopped (e.g. permission denied). The fair range still works without the meter.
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

    private var state: RideActivityAttributes.ContentState {
        .init(distanceMeters: meter.distanceMeters, meterFare: meter.fare)
    }

    private func startLiveActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attributes = RideActivityAttributes(startedAt: startedAt, estimateMin: estimate.min, estimateMax: estimate.max)
        activityID = try? Activity.request(attributes: attributes, content: .init(state: state, staleDate: nil)).id
    }

    /// Sends an update when the fare changes or every 100 m, not on every GPS fix.
    private func updateLiveActivityIfNeeded() async {
        guard let activityID else { return }
        let current = state
        if let lastSent, lastSent.meterFare == current.meterFare, current.distanceMeters - lastSent.distanceMeters < 100 {
            return
        }
        lastSent = current
        await Self.updateActivity(id: activityID, state: current)
    }

    private nonisolated static func activity(id: String) -> Activity<RideActivityAttributes>? {
        Activity<RideActivityAttributes>.activities.first { $0.id == id }
    }

    private nonisolated static func updateActivity(id: String, state: RideActivityAttributes.ContentState) async {
        await activity(id: id)?.update(.init(state: state, staleDate: nil))
    }

    private nonisolated static func endActivity(id: String) async {
        await activity(id: id)?.end(nil, dismissalPolicy: .immediate)
    }
}
