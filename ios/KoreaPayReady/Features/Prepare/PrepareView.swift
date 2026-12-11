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
        HStack(alignment: .top, spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(isChecked ? Color.accentColor : .secondary)
                    .frame(width: 32, height: 32)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.title.resolved())
            .accessibilityValue(isChecked ? Text("Done") : Text("Not done"))
            .accessibilityHint(isChecked ? "Marks this item as not done" : "Marks this item as done")

            VStack(alignment: .leading, spacing: 6) {
                Text(item.title.resolved())
                    .font(.body.weight(.semibold))
                    .strikethrough(isChecked, color: .secondary)
                Text(item.body.resolved())
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if let steps = item.steps, !steps.isEmpty {
                    StepsDisclosure(steps: steps)
                }
                AudienceTags(appliesTo: item.appliesTo)
                VerificationLabel(lastVerified: item.lastVerified)
                if let url = item.sourceURL {
                    Link("Source", destination: url)
                        .font(.caption)
                }
            }
        }
        // Several controls share one list row: borderless keeps each tap on its own control.
        .buttonStyle(.borderless)
    }
}

/// Numbered how-to steps, folded so the checklist stays easy to scan.
private struct StepsDisclosure: View {
    let steps: [LocalizedText]
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                withAnimation(.snappy) { isExpanded.toggle() }
            } label: {
                HStack(spacing: 4) {
                    Text(isExpanded ? "Hide steps" : "Show \(steps.count) steps")
                    Image(systemName: "chevron.down")
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                        .accessibilityHidden(true)
                }
                .font(.subheadline.weight(.medium))
            }

            if isExpanded {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text("\(index + 1)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(width: 20, height: 20)
                            .background(Circle().fill(Color.accentColor))
                            .accessibilityHidden(true)
                        Text(step.resolved())
                            .font(.subheadline)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Step \(index + 1): \(step.resolved())")
                }
            }
        }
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
