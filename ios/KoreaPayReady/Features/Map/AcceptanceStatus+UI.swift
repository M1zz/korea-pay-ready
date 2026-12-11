import SwiftUI

extension AcceptanceStatus {
    var title: LocalizedStringResource {
        switch self {
        case .works: "Works"
        case .mixed: "Sometimes"
        case .fails: "Doesn't work"
        case .unverified: "Not verified"
        }
    }

    /// Icon shape differs per status so color is never the only signal.
    var systemImage: String {
        switch self {
        case .works: "checkmark.circle.fill"
        case .mixed: "exclamationmark.circle.fill"
        case .fails: "xmark.circle.fill"
        case .unverified: "questionmark.circle.fill"
        }
    }

    var tint: Color {
        switch self {
        case .works: .green
        case .mixed: .orange
        case .fails: .red
        case .unverified: .gray
        }
    }
}
