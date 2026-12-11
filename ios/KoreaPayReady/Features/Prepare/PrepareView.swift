import SwiftUI

struct PrepareView: View {
    @Environment(ProfileStore.self) private var profileStore
    @State private var guide: Guide?
    @State private var loadError: String?
    @State private var isShowingOnboarding = false

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Prepare")
                .sheet(isPresented: $isShowingOnboarding) {
                    OnboardingView()
                }
                .task {
                    loadGuide()
                    if !profileStore.hasOnboarded {
                        isShowingOnboarding = true
                    }
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        if let guide {
            let sections = ChecklistEngine.sections(for: guide, profile: profileStore.profile)
            List {
                Section {
                    ProfileSummary(profile: profileStore.profile) {
                        isShowingOnboarding = true
                    }
                    ProgressHeader(
                        done: sections.flatMap(\.items).filter { profileStore.checkedItemIDs.contains($0.id) }.count,
                        total: sections.flatMap(\.items).count
                    )
                }
                ForEach(sections) { section in
                    Section {
                        ForEach(section.items) { item in
                            ChecklistRow(
                                item: item,
                                isChecked: profileStore.checkedItemIDs.contains(item.id)
                            ) {
                                profileStore.toggle(itemID: item.id)
                            }
                        }
                    } header: {
                        Label(section.title.resolved(), systemImage: section.systemImage)
                    }
                }
            }
        } else if let loadError {
            ContentUnavailableView(
                "Guide unavailable",
                systemImage: "exclamationmark.triangle",
                description: Text(loadError)
            )
        } else {
            ProgressView()
        }
    }

    private func loadGuide() {
        guard guide == nil else { return }
        do {
            guide = try GuideRepository.loadBundled()
        } catch {
            loadError = error.localizedDescription
        }
    }
}

/// Who the checklist is tailored for. Tapping it reopens the questions.
private struct ProfileSummary: View {
    let profile: TravelerProfile
    let onEdit: () -> Void

    var body: some View {
        Button(action: onEdit) {
            HStack(spacing: 12) {
                Text(profile.nationality.map(ProfileText.flag) ?? "🌐")
                    .font(.largeTitle)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Tailored for")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(profile.nationality.map(ProfileText.countryName) ?? String(localized: "Any country"))
                        .font(.headline)
                    Text(profile.cardBrands.isEmpty ? String(localized: "No cards selected") : ProfileText.brandList(profile.cardBrands))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("Change")
                    .font(.subheadline)
                    .foregroundStyle(Color.accentColor)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Changes your country and cards")
    }
}

/// Why an item is in this checklist, when it is only for some travelers.
private struct AudienceTags: View {
    let appliesTo: Applicability?

    var body: some View {
        if let codes = appliesTo?.nationalities, !codes.isEmpty {
            Label(
                "For travelers from \(codes.map(ProfileText.countryName).formatted(.list(type: .or)))",
                systemImage: "person.2"
            )
            .font(.caption)
            .foregroundStyle(Color.accentColor)
        }
        if let brands = appliesTo?.cardBrands, !brands.isEmpty {
            Label("For \(ProfileText.brandList(Set(brands), joiner: .or)) cards", systemImage: "creditcard")
                .font(.caption)
                .foregroundStyle(Color.accentColor)
        }
    }
}

private enum ProfileText {
    /// "US" -> 🇺🇸
    static func flag(_ regionCode: String) -> String {
        String(String.UnicodeScalarView(regionCode.uppercased().unicodeScalars.compactMap {
            UnicodeScalar(0x1F1A5 + $0.value)
        }))
    }

    static func countryName(_ regionCode: String) -> String {
        Locale.current.localizedString(forRegionCode: regionCode) ?? regionCode
    }

    /// Brands in a stable order, e.g. "Visa and Mastercard".
    static func brandList(_ brands: Set<CardBrand>, joiner: ListFormatStyle<StringStyle, [String]>.ListType = .and) -> String {
        CardBrand.allCases
            .filter(brands.contains)
            .map { String(localized: $0.title) }
            .formatted(.list(type: joiner))
    }
}

private struct ProgressHeader: View {
    let done: Int
    let total: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Your Korea payment checklist")
                .font(.headline)
            ProgressView(value: Double(done), total: Double(max(total, 1)))
            Text("\(done) of \(total) ready")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}

private struct ChecklistRow: View {
    let item: GuideItem
    let isChecked: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isChecked ? Color.accentColor : .secondary)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title.resolved())
                        .font(.body.weight(.semibold))
                    Text(item.body.resolved())
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    AudienceTags(appliesTo: item.appliesTo)
                    VerificationLabel(lastVerified: item.lastVerified)
                    if let url = item.sourceURL {
                        Link("Source", destination: url)
                            .font(.caption)
                    }
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isChecked ? .isSelected : [])
        .accessibilityHint(isChecked ? "Marks this item as not done" : "Marks this item as done")
    }
}

private struct VerificationLabel: View {
    let lastVerified: String?

    var body: some View {
        if let lastVerified {
            Label("Last verified \(lastVerified)", systemImage: "checkmark.seal")
                .font(.caption)
                .foregroundStyle(.secondary)
        } else {
            Label("Not verified yet", systemImage: "exclamationmark.circle")
                .font(.caption)
                .foregroundStyle(.orange)
        }
    }
}
