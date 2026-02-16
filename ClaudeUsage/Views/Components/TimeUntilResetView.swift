import SwiftUI

struct TimeUntilResetView: View {
    let days: Int
    let hours: Int
    let resetPeriod: ResetPeriod

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "clock.arrow.circlepath")
                .foregroundStyle(.secondary)
                .font(.caption)

            if days > 0 {
                Text("Resets in \(days)d \(hours)h")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("Resets in \(hours)h")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
