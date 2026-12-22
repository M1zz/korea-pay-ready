import SwiftUI

struct PrepareView: View {
    @Environment(ProfileStore.self) private var profileStore
    @State private var guide: Guide?
    @State private var loadError: String?
    @State private var isShowingOnboarding = false
    @AppStorage("hasLearnedSwipe") private var hasLearnedSwipe = false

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
                if !hasLearnedSwipe {
                    Section {
                        SwipeHintCard { hasLearnedSwipe = true }
                    }
                }
                ForEach(sections) { section in
                    Section {
                        ForEach(section.items) { item in
                            row(for: item)
                        }
                    } header: {
                        Label(section.title.resolved(), systemImage: section.systemImage)
                            .font(.headline)
                            .foregroundStyle(.primary)
                            .textCase(nil)
                    }
                }
                TipMenu()
            }
            .animation(.snappy, value: hasLearnedSwipe)
            .sensoryFeedback(trigger: profileStore.checkedItemIDs.count) { old, new in
                new > old ? .success : nil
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

    /// One line per item; details open on tap, swipe right to check it off.
    private func row(for item: GuideItem) -> some View {
        let isChecked = profileStore.checkedItemIDs.contains(item.id)
        return NavigationLink {
            GuideItemDetailView(item: item)
        } label: {
            ChecklistRow(title: item.title.resolved(), isChecked: isChecked)
        }
        .accessibilityIdentifier("checklist.\(item.id)")
        .swipeActions(edge: .leading, allowsFullSwipe: true) {
            Button {
                hasLearnedSwipe = true
                profileStore.toggle(itemID: item.id)
            } label: {
                if isChecked {
                    Label("Undo", systemImage: "arrow.uturn.backward")
                } else {
                    Label("Done", systemImage: "checkmark")
                }
            }
            .tint(isChecked ? .gray : .green)
            .accessibilityIdentifier("checklist.swipeAction")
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
struct AudienceTags: View {
    let appliesTo: Applicability?

    var body: some View {
        if let codes = appliesTo?.nationalities, !codes.isEmpty {
            Label(
                "For travelers from \(codes.map(ProfileText.countryName).formatted(.list(type: .or)))",
                systemImage: "person.2"
            )
            .font(.subheadline)
            .foregroundStyle(Color.accentColor)
        }
        if let brands = appliesTo?.cardBrands, !brands.isEmpty {
            Label("For \(ProfileText.brandList(Set(brands), joiner: .or)) cards", systemImage: "creditcard")
                .font(.subheadline)
                .foregroundStyle(Color.accentColor)
        }
    }
}

enum ProfileText {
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
    let title: String
    let isChecked: Bool

    var body: some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.body.weight(.medium))
                .foregroundStyle(isChecked ? .secondary : .primary)
                .strikethrough(isChecked, color: .secondary)
            Spacer(minLength: 0)
            if isChecked {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(.green)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
        .accessibilityValue(isChecked ? Text("Done") : Text("Not done"))
    }
}

/// First-run coach: a tiny row slides right to show the gesture.
private struct SwipeHintCard: View {
    let onDismiss: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isSlid = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Swipe right to check off")
                        .font(.headline)
                    Text("Tap an item to see the details.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button("Got it", action: onDismiss)
                    .font(.subheadline.weight(.semibold))
                    .buttonStyle(.borderless)
            }

            ZStack(alignment: .leading) {
                Color.green
                    .overlay(alignment: .leading) {
                        Image(systemName: "checkmark")
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                            .padding(.leading, 22)
                    }
                HStack(spacing: 10) {
                    Image(systemName: "hand.point.up.left.fill")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                    Capsule()
                        .fill(.secondary.opacity(0.4))
                        .frame(width: 130, height: 10)
                    Spacer()
                }
                .padding(.horizontal, 14)
                .frame(maxHeight: .infinity)
                .background(Color(.systemBackground))
                .offset(x: isSlid ? 68 : 0)
            }
            .frame(height: 48)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .accessibilityHidden(true)
        }
        .padding(.vertical, 4)
        .onAppear {
            if reduceMotion {
                isSlid = true
            } else {
                withAnimation(.easeInOut(duration: 0.9).delay(0.4).repeatForever(autoreverses: true)) {
                    isSlid = true
                }
            }
        }
    }
}

struct VerificationLabel: View {
    let lastVerified: String?

    var body: some View {
        if let lastVerified {
            Label("Last verified \(lastVerified)", systemImage: "checkmark.seal")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        } else {
            Label("Not verified yet", systemImage: "exclamationmark.circle")
                .font(.subheadline)
                .foregroundStyle(.orange)
        }
    }
}
