import SwiftUI

struct SettingsView: View {
    @Bindable var viewModel: UsageViewModel
    @State private var editableConfig: PlanConfig
    @Environment(\.dismiss) private var dismiss

    init(viewModel: UsageViewModel) {
        self.viewModel = viewModel
        _editableConfig = State(initialValue: viewModel.config)
    }

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Settings")
                    .font(.headline)
                Spacer()
                Button("Done") {
                    viewModel.updateConfig(editableConfig)
                    viewModel.showingSettings = false
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }

            Form {
                Section("Plan") {
                    Picker("Plan Type", selection: $editableConfig.planType) {
                        ForEach(PlanType.allCases, id: \.self) { plan in
                            Text(plan.rawValue).tag(plan)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Reset Period") {
                    Picker("Reset Period", selection: $editableConfig.resetPeriod) {
                        ForEach(ResetPeriod.allCases, id: \.self) { period in
                            Text(period.rawValue).tag(period)
                        }
                    }
                    .pickerStyle(.segmented)

                    if editableConfig.resetPeriod == .monthly {
                        Stepper("Reset day: \(editableConfig.resetDayOfMonth)", value: $editableConfig.resetDayOfMonth, in: 1...28)
                    }
                }

                Section("Data Source") {
                    TextField("Stats file path", text: $editableConfig.statsFilePath)
                        .textFieldStyle(.roundedBorder)
                        .font(.caption)
                }

                Section("Custom Limits") {
                    Toggle("Use custom limits", isOn: $editableConfig.useCustomLimits)

                    if editableConfig.useCustomLimits {
                        ForEach(["opus", "sonnet", "haiku"], id: \.self) { family in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(family.capitalized)
                                    .font(.caption)
                                    .fontWeight(.medium)
                                HStack {
                                    Text("Output:")
                                        .font(.caption2)
                                    TextField("Tokens", value: Binding(
                                        get: { editableConfig.customLimits[family]?.outputTokens ?? 0 },
                                        set: { newValue in
                                            var limit = editableConfig.customLimits[family] ?? TokenLimit(outputTokens: 0, totalTokens: 0)
                                            limit.outputTokens = newValue
                                            editableConfig.customLimits[family] = limit
                                        }
                                    ), format: .number)
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 100)

                                    Text("Total:")
                                        .font(.caption2)
                                    TextField("Tokens", value: Binding(
                                        get: { editableConfig.customLimits[family]?.totalTokens ?? 0 },
                                        set: { newValue in
                                            var limit = editableConfig.customLimits[family] ?? TokenLimit(outputTokens: 0, totalTokens: 0)
                                            limit.totalTokens = newValue
                                            editableConfig.customLimits[family] = limit
                                        }
                                    ), format: .number)
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 100)
                                }
                            }
                        }
                    }
                }
            }
            .formStyle(.grouped)
        }
        .padding()
        .frame(width: 340)
    }
}
