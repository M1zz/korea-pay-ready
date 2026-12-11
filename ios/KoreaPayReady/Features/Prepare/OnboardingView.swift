import SwiftUI

/// Two questions. Phone OS is not asked: this app runs on iOS, so it is set automatically.
struct OnboardingView: View {
    @Environment(ProfileStore.self) private var profileStore
    @Environment(\.dismiss) private var dismiss

    @State private var nationality: String = ""
    @State private var cardBrands: Set<CardBrand> = []

    /// Short list for the MVP. Extend from analytics later.
    private let regionCodes = [
        "US", "CN", "JP", "TW", "HK", "SG", "TH", "VN", "PH", "ID",
        "MY", "AU", "CA", "GB", "DE", "FR", "IN", "MN", "RU",
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Nationality", selection: $nationality) {
                        Text("Prefer not to say").tag("")
                        ForEach(sortedRegionCodes, id: \.self) { code in
                            Text(regionName(code)).tag(code)
                        }
                    }
                } header: {
                    Text("Where are you from?")
                } footer: {
                    Text("Some tips depend on where your card was issued.")
                }

                Section {
                    ForEach(CardBrand.allCases) { brand in
                        Toggle(isOn: binding(for: brand)) {
                            Text(brand.title)
                        }
                    }
                } header: {
                    Text("Which cards will you bring?")
                }
            }
            .navigationTitle("Get ready for Korea")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        profileStore.save(
                            TravelerProfile(
                                nationality: nationality.isEmpty ? nil : nationality,
                                cardBrands: cardBrands,
                                os: .iOS
                            )
                        )
                        dismiss()
                    }
                }
            }
            .onAppear {
                nationality = profileStore.profile.nationality ?? ""
                cardBrands = profileStore.profile.cardBrands
            }
        }
        .interactiveDismissDisabled(!profileStore.hasOnboarded)
    }

    private var sortedRegionCodes: [String] {
        regionCodes.sorted { regionName($0) < regionName($1) }
    }

    private func regionName(_ code: String) -> String {
        Locale.current.localizedString(forRegionCode: code) ?? code
    }

    private func binding(for brand: CardBrand) -> Binding<Bool> {
        Binding(
            get: { cardBrands.contains(brand) },
            set: { isOn in
                if isOn { cardBrands.insert(brand) } else { cardBrands.remove(brand) }
            }
        )
    }
}
