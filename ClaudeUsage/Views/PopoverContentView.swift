import SwiftUI

struct PopoverContentView: View {
    @Bindable var viewModel: UsageViewModel

    var body: some View {
        Group {
            if viewModel.showingSettings {
                SettingsView(viewModel: viewModel)
            } else {
                mainContent
            }
        }
        .frame(width: 340)
    }

    private var mainContent: some View {
        ScrollView {
            VStack(spacing: 12) {
                // Header
                HStack {
                    Image(systemName: "sparkle")
                        .foregroundStyle(.purple)
                    Text("Claude Usage")
                        .font(.title2)
                        .fontWeight(.semibold)
                    Spacer()
                    Button {
                        viewModel.showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                            .font(.title3)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.bottom, 4)

                if let error = viewModel.errorMessage {
                    GlassCard {
                        Label(error, systemImage: "exclamationmark.triangle")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }

                // Summary
                UsageSummaryView(
                    messages: viewModel.periodMessages,
                    sessions: viewModel.periodSessions,
                    toolCalls: viewModel.periodToolCalls
                )

                // Model cards
                ForEach(viewModel.modelUsages) { usage in
                    ModelUsageCard(usage: usage)
                }

                // Reset countdown
                if let reset = viewModel.timeUntilReset {
                    TimeUntilResetView(
                        days: reset.days,
                        hours: reset.hours,
                        resetPeriod: viewModel.config.resetPeriod
                    )
                }

                // Trends
                TrendsChartView(data: viewModel.chartData)

                // Plan badge
                HStack {
                    Text(viewModel.config.planType.rawValue)
                        .font(.caption2)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())

                    Spacer()

                    Button("Refresh") {
                        viewModel.reload()
                    }
                    .buttonStyle(.plain)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    Button("Quit") {
                        NSApplication.shared.terminate(nil)
                    }
                    .buttonStyle(.plain)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
            .padding(16)
        }
        .frame(maxHeight: 500)
    }
}
