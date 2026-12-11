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
                .toolbar {
                    Button("Edit profile", systemImage: "person.crop.circle") {
                        isShowingOnboarding = true
                    }
                }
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
                ProgressHeader(
                    done: sections.flatMap(\.items).filter { profileStore.checkedItemIDs.contains($0.id) }.count,
                    total: sections.flatMap(\.items).count
                )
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
