import SwiftUI

/// After the ride: the visitor enters what they paid. If it is far above the fair range, help them report it.
struct EndRideView: View {
    let ride: RideLog
    let complaint: FareRules.Complaint?
    let onSave: (RideLog) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var actualFare: Int?
    @State private var saved: RideLog?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Fare on the meter", value: $actualFare, format: .number)
                        .keyboardType(.numberPad)
                        .font(.title2)
                } header: {
                    Text("What did you pay?")
                } footer: {
                    Text("Fair range: \(fareRange(ride.estimate))")
                }

                if let saved, saved.looksOvercharged {
                    OverchargeSection(ride: saved, complaint: complaint)
                } else if saved != nil {
                    Section {
                        Label("Your fare was within a fair range.", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    }
                }
            }
            .navigationTitle("Ride ended")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    if saved == nil {
                        Button("Save") { save() }
                            .disabled(actualFare == nil)
                    } else {
                        Button("Done") { dismiss() }
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    if saved == nil {
                        Button("Skip") {
                            onSave(ride)
                            dismiss()
                        }
                    }
                }
            }
            .interactiveDismissDisabled(saved == nil)
        }
    }

    private func save() {
        var log = ride
        log.actualFare = actualFare
        onSave(log)
        saved = log
    }
}

private struct OverchargeSection: View {
    let ride: RideLog
    let complaint: FareRules.Complaint?

    var body: some View {
        Section {
            Label("This looks well above a fair fare.", systemImage: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            Text(complaintText)
                .font(.callout)
                .textSelection(.enabled)
            ShareLink(item: complaintText) {
                Label("Copy or share this text", systemImage: "square.and.arrow.up")
            }
            if let complaint {
                if let phone = URL(string: "tel:\(complaint.phone)") {
                    Link(destination: phone) {
                        Label("Call the Dasan Call Center", systemImage: "phone")
                    }
                }
                Text(complaint.phoneSteps)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Link(destination: complaint.infoURL) {
                    Label("How to report in Seoul", systemImage: "safari")
                }
            }
        } header: {
            Text("Report overcharging")
        } footer: {
            Text("Add the taxi's plate number. It is on the receipt and on the dashboard.")
        }
    }

    /// Plain English on purpose: this is pasted into the official report.
    private var complaintText: String {
        let date = ride.startedAt.formatted(
            Date.FormatStyle(date: .long, time: .shortened, locale: Locale(identifier: "en_US"), timeZone: FareEngine.seoulTimeZone)
        )
        return """
        I took a taxi in Seoul on \(date) from \(ride.origin.name) to \(ride.destination.name). \
        I paid KRW \(ride.actualFare ?? 0). A fair fare for this route is about KRW \(ride.estimate.min)–\(ride.estimate.max). \
        Taxi plate number: ________. Please review this ride.
        """
    }
}

func fareRange(_ estimate: FareEstimate) -> String {
    let style = IntegerFormatStyle<Int>.Currency(code: "KRW")
    return "\(estimate.min.formatted(style)) – \(estimate.max.formatted(style))"
}
