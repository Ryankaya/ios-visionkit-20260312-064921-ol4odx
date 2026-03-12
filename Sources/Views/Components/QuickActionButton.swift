import SwiftUI

struct QuickActionButton: View {
    let action: JobSiteAction
    let isEnabled: Bool
    let onTap: () -> Void

    private var tint: Color {
        switch action {
        case .checkInCrew: return Color(red: 0.15, green: 0.51, blue: 0.98)
        case .startSafetyAudit: return Color(red: 0.08, green: 0.66, blue: 0.54)
        case .reportIssue: return Color(red: 0.93, green: 0.42, blue: 0.18)
        case .closeTask: return Color(red: 0.43, green: 0.36, blue: 0.94)
        }
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: action.symbolName)
                    .font(.title3)
                Text(action.title)
                    .font(.headline)
                Text(action.subtitle)
                    .font(.caption)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 120, alignment: .leading)
            .padding(14)
            .background(
                LinearGradient(
                    colors: [tint.opacity(0.95), tint.opacity(0.65)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
            )
            .opacity(isEnabled ? 1.0 : 0.45)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }
}
