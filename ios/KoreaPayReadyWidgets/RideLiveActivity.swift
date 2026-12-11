import ActivityKit
import SwiftUI
import WidgetKit

/// Fair Fare ride in progress (Phase 4): elapsed time, distance so far, estimated range.
struct RideLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: RideActivityAttributes.self) { context in
            VStack(alignment: .leading, spacing: 8) {
                Label("Fair fare", systemImage: "car")
                    .font(.headline)
                FareRangeText(attributes: context.attributes)
                    .font(.title2.bold())
                HStack {
                    Label {
                        Text(timerInterval: context.attributes.startedAt...Date.distantFuture, countsDown: false)
                    } icon: {
                        Image(systemName: "clock")
                    }
                    Spacer()
                    DistanceText(meters: context.state.distanceMeters)
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
            .padding()
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label("Fair fare", systemImage: "car")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    DistanceText(meters: context.state.distanceMeters)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    FareRangeText(attributes: context.attributes)
                        .font(.title3.bold())
                }
            } compactLeading: {
                Image(systemName: "car")
                    .accessibilityLabel("Taxi ride")
            } compactTrailing: {
                Text(timerInterval: context.attributes.startedAt...Date.distantFuture, countsDown: false)
                    .monospacedDigit()
                    .frame(maxWidth: 44)
            } minimal: {
                Image(systemName: "car")
                    .accessibilityLabel("Taxi ride")
            }
        }
    }
}

private struct FareRangeText: View {
    let attributes: RideActivityAttributes

    var body: some View {
        Text("\(attributes.estimateMin, format: .currency(code: "KRW")) – \(attributes.estimateMax, format: .currency(code: "KRW"))")
    }
}

private struct DistanceText: View {
    let meters: Double

    var body: some View {
        Text(Measurement(value: meters, unit: UnitLength.meters), format: .measurement(width: .abbreviated, usage: .road))
    }
}
