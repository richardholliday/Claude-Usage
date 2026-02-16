import Foundation

enum PlanType: String, CaseIterable, Codable {
    case pro = "Pro"
    case max5x = "Max 5x"
    case max20x = "Max 20x"

    var defaultLimits: [String: TokenLimit] {
        switch self {
        case .pro:
            return [
                "opus": TokenLimit(outputTokens: 500_000, totalTokens: 50_000_000),
                "sonnet": TokenLimit(outputTokens: 2_000_000, totalTokens: 100_000_000),
                "haiku": TokenLimit(outputTokens: 5_000_000, totalTokens: 200_000_000),
            ]
        case .max5x:
            return [
                "opus": TokenLimit(outputTokens: 2_500_000, totalTokens: 250_000_000),
                "sonnet": TokenLimit(outputTokens: 10_000_000, totalTokens: 500_000_000),
                "haiku": TokenLimit(outputTokens: 25_000_000, totalTokens: 1_000_000_000),
            ]
        case .max20x:
            return [
                "opus": TokenLimit(outputTokens: 10_000_000, totalTokens: 1_000_000_000),
                "sonnet": TokenLimit(outputTokens: 40_000_000, totalTokens: 2_000_000_000),
                "haiku": TokenLimit(outputTokens: 100_000_000, totalTokens: 4_000_000_000),
            ]
        }
    }
}

struct TokenLimit: Codable, Equatable {
    var outputTokens: Int
    var totalTokens: Int
}

enum ResetPeriod: String, CaseIterable, Codable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"

    var calendarComponent: Calendar.Component {
        switch self {
        case .daily: return .day
        case .weekly: return .weekOfYear
        case .monthly: return .month
        }
    }
}

struct PlanConfig: Codable {
    var planType: PlanType
    var resetPeriod: ResetPeriod
    var customLimits: [String: TokenLimit]
    var useCustomLimits: Bool
    var statsFilePath: String
    var resetDayOfMonth: Int

    static let `default` = PlanConfig(
        planType: .pro,
        resetPeriod: .monthly,
        customLimits: [:],
        useCustomLimits: false,
        statsFilePath: "~/.claude/stats-cache.json",
        resetDayOfMonth: 1
    )

    var effectiveLimits: [String: TokenLimit] {
        useCustomLimits ? customLimits : planType.defaultLimits
    }

    func limitForModel(_ modelId: String) -> TokenLimit? {
        let limits = effectiveLimits
        let normalised = ModelNames.modelFamily(for: modelId)
        return limits[normalised]
    }
}
