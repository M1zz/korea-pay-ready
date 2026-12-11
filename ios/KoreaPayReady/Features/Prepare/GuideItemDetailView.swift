import SwiftUI

/// Everything about one checklist item, in reading size, with one clear action at the bottom.
struct GuideItemDetailView: View {
    let item: GuideItem
    @Environment(ProfileStore.self) private var profileStore
    @Environment(\.dismiss) private var dismiss

    private var isChecked: Bool { profileStore.checkedItemIDs.contains(item.id) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 14) {
                    Text(item.title.resolved())
                        .font(.title2.bold())
                    Text(item.body.resolved())
                        .font(.body)
                        .lineSpacing(3)
                    AudienceTags(appliesTo: item.appliesTo)
                }

                if let steps = item.steps, !steps.isEmpty {
                    VStack(alignment: .leading, spacing: 18) {
                        Text("How to")
                            .font(.headline)
                        ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                            HStack(alignment: .firstTextBaseline, spacing: 14) {
                                Text("\(index + 1)")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.white)
                                    .frame(width: 28, height: 28)
                                    .background(Circle().fill(Color.accentColor))
                                    .accessibilityHidden(true)
                                Text(step.resolved())
                                    .font(.body)
                                    .lineSpacing(3)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel("Step \(index + 1): \(step.resolved())")
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    VerificationLabel(lastVerified: item.lastVerified)
                    if let url = item.sourceURL {
                        Link(destination: url) {
                            Label("Source", systemImage: "arrow.up.right.square")
                                .font(.subheadline)
                        }
                    }
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button {
                let wasChecked = isChecked
                profileStore.toggle(itemID: item.id)
                if !wasChecked { dismiss() }
            } label: {
                Group {
                    if isChecked {
                        Label("Mark as not done", systemImage: "arrow.uturn.backward")
                    } else {
                        Label("Mark as done", systemImage: "checkmark")
                    }
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .tint(isChecked ? .gray : .green)
            .padding(.horizontal, 20)
            .padding(.bottom, 8)
            .accessibilityIdentifier("detail.toggle")
        }
    }
}
