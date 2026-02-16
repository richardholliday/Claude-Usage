import SwiftUI
import Charts

enum ChartMetric: String, CaseIterable {
    case messages = "Messages"
    case toolCalls = "Tool Calls"
    case sessions = "Sessions"
}

struct TrendsChartView: View {
    let data: [DailyChartPoint]
    @State private var selectedMetric: ChartMetric = .messages

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Trends")
                        .font(.headline)
                        .fontWeight(.medium)
                    Spacer()
                    Picker("Metric", selection: $selectedMetric) {
                        ForEach(ChartMetric.allCases, id: \.self) { metric in
                            Text(metric.rawValue).tag(metric)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 200)
                }

                if data.isEmpty {
                    Text("No data for the last 30 days")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, minHeight: 120, alignment: .center)
                } else {
                    Chart(data) { point in
                        LineMark(
                            x: .value("Date", point.date),
                            y: .value(selectedMetric.rawValue, valueFor(point))
                        )
                        .foregroundStyle(.blue)
                        .interpolationMethod(.catmullRom)

                        AreaMark(
                            x: .value("Date", point.date),
                            y: .value(selectedMetric.rawValue, valueFor(point))
                        )
                        .foregroundStyle(.blue.opacity(0.1))
                        .interpolationMethod(.catmullRom)

                        PointMark(
                            x: .value("Date", point.date),
                            y: .value(selectedMetric.rawValue, valueFor(point))
                        )
                        .foregroundStyle(.blue)
                        .symbolSize(20)
                    }
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                            AxisGridLine()
                            AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                        }
                    }
                    .chartYAxis {
                        AxisMarks { _ in
                            AxisGridLine()
                            AxisValueLabel()
                        }
                    }
                    .frame(height: 120)
                }
            }
        }
    }

    private func valueFor(_ point: DailyChartPoint) -> Int {
        switch selectedMetric {
        case .messages: return point.messages
        case .toolCalls: return point.toolCalls
        case .sessions: return point.sessions
        }
    }
}
