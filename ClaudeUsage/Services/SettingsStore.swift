import Foundation

final class SettingsStore {
    private static let configKey = "planConfiguration"

    static func load() -> PlanConfig {
        guard let data = UserDefaults.standard.data(forKey: configKey),
              let config = try? JSONDecoder().decode(PlanConfig.self, from: data)
        else {
            return .default
        }
        return config
    }

    static func save(_ config: PlanConfig) {
        guard let data = try? JSONEncoder().encode(config) else { return }
        UserDefaults.standard.set(data, forKey: configKey)
    }
}
