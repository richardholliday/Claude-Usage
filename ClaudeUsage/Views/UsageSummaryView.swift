import SwiftUI

struct UsageSummaryView: View {
    let messages: Int
    let sessions: Int
    let toolCalls: Int

    var body: some View {
        GlassCard {
            HStack(spacing: 0) {
                summaryItem(icon: "bubble.left.and.bubble.right", value: "\(messages)", label: "Messages")
                Spacer()
                summaryItem(icon: "terminal", value: "\(sessions)", label: "Sessions")
                Spacer()
                summaryItem(icon: "wrench.and.screwdriver", value: "\(toolCalls)", label: "Tool Calls")
            }
        }
    }

    private func summaryItem(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3)
                .fontWeight(.semibold)
                .monospacedDigit()
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
