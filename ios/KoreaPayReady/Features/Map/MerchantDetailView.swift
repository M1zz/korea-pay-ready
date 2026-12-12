import SwiftUI

struct MerchantDetailView: View {
    let merchant: Merchant

    @Environment(ReportStore.self) private var reportStore
    @Environment(ProfileStore.self) private var profileStore
    @State private var message: LocalizedStringResource?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    LabeledContent("Korean name", value: merchant.nameKo)
                    LabeledContent("Area", value: merchant.district)
                    if merchant.source == .merchantVerified {
                        Label("Verified by the store", systemImage: "checkmark.seal.fill")
                    }
                }

                Section {
                    ForEach(PaymentMethod.reportable) { method in
                        MethodRow(
                            method: method,
                            status: reportStore.status(for: method, merchantId: merchant.id),
                            count: reportStore.reportCount(for: method, merchantId: merchant.id)
                        )
                    }
                } header: {
                    Text("Payment methods")
                } footer: {
                    Text("Based on visitor reports from the last 30 days.")
                }

                Section {
                    ForEach(PaymentMethod.reportable) { method in
                        HStack {
                            Text(method.title)
                            Spacer()
                            Button("Worked", systemImage: "hand.thumbsup") {
                                submit(method, outcome: .worked)
                            }
                            .buttonStyle(.bordered)
                            .tint(.green)
                            Button("Didn't", systemImage: "hand.thumbsdown") {
                                submit(method, outcome: .failed)
                            }
                            .buttonStyle(.bordered)
                            .tint(.red)
                        }
                        .labelStyle(.iconOnly)
                    }
                } header: {
                    Text("Just paid here? Tell other visitors")
                } footer: {
                    if let message {
                        Text(message)
                    }
                }

                #if DEBUG
                Section("Debug") {
                    Button("Add 4 sample 'worked' reports for foreign card") {
                        reportStore.addSampleReports(
                            merchantId: merchant.id,
                            method: .foreignCard,
                            outcomes: [.worked, .worked, .worked, .worked]
                        )
                    }
                }
                #endif
            }
            .navigationTitle(merchant.nameEn)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func submit(_ method: PaymentMethod, outcome: PaymentReport.Outcome) {
        let report = PaymentReport(
            merchantId: merchant.id,
            method: method,
            outcome: outcome,
            cardBrand: profileStore.profile.cardBrands.first,
            installId: profileStore.installId
        )
        switch reportStore.submit(report) {
        case .accepted:
            message = "Thanks! Your report helps the next visitor."
            Task {
                await reportStore.sync()
                if reportStore.pendingIDs.contains(report.id) {
                    message = "Saved on this iPhone. It will be shared once you're online and signed in to iCloud."
                }
            }
        case .alreadyReportedToday:
            message = "You already reported this store today."
        }
    }
}

private struct MethodRow: View {
    let method: PaymentMethod
    let status: AcceptanceStatus
    let count: Int

    var body: some View {
        HStack {
            Label {
                Text(method.title)
            } icon: {
                Image(systemName: method.systemImage)
            }
            Spacer()
            Label {
                Text(status.title)
            } icon: {
                Image(systemName: status.systemImage)
                    .foregroundStyle(status.tint)
            }
            .font(.subheadline)
            Text("(\(count))")
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel(Text("\(count) reports"))
        }
        .accessibilityElement(children: .combine)
    }
}
