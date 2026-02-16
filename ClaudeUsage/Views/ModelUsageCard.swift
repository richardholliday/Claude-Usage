import SwiftUI

struct ModelUsageCard: View {
    let usage: ModelUsageInfo

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: usage.sfSymbol)
                        .foregroundStyle(usage.warningLevel.color)
                        .font(.caption)

                    Text(usage.displayName)
                        .font(.headline)
                        .fontWeight(.medium)

                    Spacer()

                    if usage.warningLevel >= .high {
                        warningBadge
                    }
                }

                if usage.outputLimit > 0 {
                    UsageGauge(
                        value: usage.outputPercentage,
                        label: "Output",
                        detail: "\(TokenFormatter.format(usage.outputTokens)) / \(TokenFormatter.format(usage.outputLimit))"
                    )
                }

                if usage.totalLimit > 0 {
                    UsageGauge(
                        value: usage.totalPercentage,
                        label: "Total",
                        detail: "\(TokenFormatter.format(usage.totalTokens)) / \(TokenFormatter.format(usage.totalLimit))"
                    )
                }

                if usage.outputLimit == 0 && usage.totalLimit == 0 {
                    HStack {
                        Text("Output: \(TokenFormatter.format(usage.outputTokens))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("Total: \(TokenFormatter.format(usage.totalTokens))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    private var warningBadge: some View {
        Text(usage.warningLevel == .exceeded ? "EXCEEDED" : "HIGH")
            .font(.caption2)
            .fontWeight(.bold)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(usage.warningLevel.color.opacity(0.2))
            .foregroundStyle(usage.warningLevel.color)
            .clipShape(Capsule())
    }
}
