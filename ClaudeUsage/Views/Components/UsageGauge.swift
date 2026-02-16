import SwiftUI

struct UsageGauge: View {
    let value: Double  // 0-100+
    let label: String
    let detail: String

    private var clampedValue: Double {
        min(value, 100)
    }

    private var gaugeColor: Color {
        WarningLevel.from(percentage: value).color
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(.quaternary)
                        .frame(height: 6)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(gaugeColor)
                        .frame(width: geometry.size.width * clampedValue / 100, height: 6)
                }
            }
            .frame(height: 6)
        }
    }
}
