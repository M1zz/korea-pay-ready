import ActivityKit
import SwiftUI
import WidgetKit

/// Fair Fare ride in progress (Phase 4): elapsed time, distance so far, estimated range.
struct RideLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: RideActivityAttributes.self) { context in
            VStack(alignment: .leading, spacing: 8) {
                Label("Meter should show about", systemImage: "car")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(context.state.meterFare, format: .currency(code: "KRW"))
                    .font(.title.bold())
                    .contentTransition(.numericText())
                HStack(spacing: 4) {
                    Text("Fair range")
                    FareRangeText(attributes: context.attributes)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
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
                    VStack(spacing: 2) {
                        Text(context.state.meterFare, format: .currency(code: "KRW"))
                            .font(.title2.bold())
                        FareRangeText(attributes: context.attributes)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            } compactLeading: {
                Image(systemName: "car")
                    .accessibilityLabel("Taxi ride")
            } compactTrailing: {
                Text(context.state.meterFare, format: .currency(code: "KRW"))
                    .monospacedDigit()
                    .frame(maxWidth: 72)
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
