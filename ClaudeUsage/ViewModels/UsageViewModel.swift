import Foundation
import SwiftUI

enum WarningLevel: Comparable, Sendable {
    case normal
    case elevated   // 70-89%
    case high       // 90-99%
    case exceeded   // >= 100%

    var color: Color {
        switch self {
        case .normal: return .green
        case .elevated: return .yellow
        case .high: return .orange
        case .exceeded: return .red
        }
    }

    static func from(percentage: Double) -> WarningLevel {
        if percentage >= 100 { return .exceeded }
        if percentage >= 90 { return .high }
        if percentage >= 70 { return .elevated }
        return .normal
    }
}

struct ModelUsageInfo: Identifiable, Sendable {
    let id: String  // model ID
    let displayName: String
    let sfSymbol: String
    let outputTokens: Int
    let totalTokens: Int
    let outputLimit: Int
    let totalLimit: Int
    let outputPercentage: Double
    let totalPercentage: Double
    let warningLevel: WarningLevel
}

struct DailyChartPoint: Identifiable, Sendable {
    let id = UUID()
    let date: Date
    let messages: Int
    let toolCalls: Int
    let sessions: Int
}

@Observable
final class UsageViewModel {
    var statsData: StatsData?
    var config: PlanConfig
    var modelUsages: [ModelUsageInfo] = []
    var chartData: [DailyChartPoint] = []
    var errorMessage: String?
    var worstWarningLevel: WarningLevel = .normal
    var highestPercentage: Int = 0
    var showingSettings = false

    // Period summary
    var periodMessages: Int = 0
    var periodSessions: Int = 0
    var periodToolCalls: Int = 0

    private var fileMonitor: StatsFileMonitor?

    init() {
        config = SettingsStore.load()
        reload()
        startMonitoring()
    }

    func reload() {
        do {
            let stats = try StatsLoader.load(from: config.statsFilePath)
            statsData = stats
            errorMessage = nil
            recalculate()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateConfig(_ newConfig: PlanConfig) {
        config = newConfig
        SettingsStore.save(newConfig)
        recalculate()
        startMonitoring()
    }

    var timeUntilReset: (days: Int, hours: Int)? {
        let calendar = Calendar.current
        let now = Date()

        switch config.resetPeriod {
        case .daily:
            guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) else { return nil }
            let components = calendar.dateComponents([.hour, .minute], from: now, to: tomorrow)
            return (0, components.hour ?? 0)

        case .weekly:
            guard let nextWeek = calendar.date(byAdding: .weekOfYear, value: 1, to: now),
                  let startOfNextWeek = calendar.dateInterval(of: .weekOfYear, for: nextWeek)?.start
            else { return nil }
            let components = calendar.dateComponents([.day, .hour], from: now, to: startOfNextWeek)
            return (components.day ?? 0, components.hour ?? 0)

        case .monthly:
            var resetComponents = calendar.dateComponents([.year, .month], from: now)
            resetComponents.day = config.resetDayOfMonth
            var resetDate = calendar.date(from: resetComponents) ?? now
            if resetDate <= now {
                resetDate = calendar.date(byAdding: .month, value: 1, to: resetDate) ?? now
            }
            let components = calendar.dateComponents([.day, .hour], from: now, to: resetDate)
            return (components.day ?? 0, components.hour ?? 0)
        }
    }

    // MARK: - Private

    private func startMonitoring() {
        fileMonitor?.stop()
        fileMonitor = StatsFileMonitor { [weak self] in
            self?.reload()
        }
        fileMonitor?.start(path: config.statsFilePath)
    }

    private func recalculate() {
        guard let stats = statsData else { return }

        let periodStart = periodStartDate()

        // Filter daily activity to current period
        let periodActivity = stats.dailyActivity.filter { activity in
            guard let date = activity.parsedDate else { return false }
            return date >= periodStart
        }

        periodMessages = periodActivity.reduce(0) { $0 + $1.messageCount }
        periodSessions = periodActivity.reduce(0) { $0 + $1.sessionCount }
        periodToolCalls = periodActivity.reduce(0) { $0 + $1.toolCallCount }

        // Calculate per-model usage from dailyModelTokens within period
        var periodTokensByModel: [String: Int] = [:]
        for entry in stats.dailyModelTokens {
            guard let date = entry.parsedDate, date >= periodStart else { continue }
            for (model, tokens) in entry.tokensByModel {
                periodTokensByModel[model, default: 0] += tokens
            }
        }

        // Build model usage info
        var usages: [ModelUsageInfo] = []
        var worstLevel: WarningLevel = .normal
        var maxPct: Double = 0

        for (modelId, usage) in stats.modelUsage {
            let limit = config.limitForModel(modelId)
            let outputLimit = limit?.outputTokens ?? 0
            let totalLimit = limit?.totalTokens ?? 0

            let outputPct = outputLimit > 0 ? TokenFormatter.percentage(usage.outputTokens, of: outputLimit) : 0
            let totalPct = totalLimit > 0 ? TokenFormatter.percentage(usage.totalTokens, of: totalLimit) : 0
            let maxModelPct = max(outputPct, totalPct)
            let level = WarningLevel.from(percentage: maxModelPct)

            let info = ModelUsageInfo(
                id: modelId,
                displayName: ModelNames.displayName(for: modelId),
                sfSymbol: ModelNames.sfSymbol(for: modelId),
                outputTokens: usage.outputTokens,
                totalTokens: usage.totalTokens,
                outputLimit: outputLimit,
                totalLimit: totalLimit,
                outputPercentage: outputPct,
                totalPercentage: totalPct,
                warningLevel: level
            )
            usages.append(info)

            if level > worstLevel { worstLevel = level }
            if maxModelPct > maxPct { maxPct = maxModelPct }
        }

        usages.sort { ModelNames.sortOrder(for: $0.id) < ModelNames.sortOrder(for: $1.id) }
        modelUsages = usages
        worstWarningLevel = worstLevel
        highestPercentage = Int(maxPct)

        // Chart data (last 30 days)
        let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        chartData = stats.dailyActivity.compactMap { activity -> DailyChartPoint? in
            guard let date = activity.parsedDate, date >= thirtyDaysAgo else { return nil }
            return DailyChartPoint(
                date: date,
                messages: activity.messageCount,
                toolCalls: activity.toolCallCount,
                sessions: activity.sessionCount
            )
        }.sorted { $0.date < $1.date }
    }

    private func periodStartDate() -> Date {
        let calendar = Calendar.current
        let now = Date()

        switch config.resetPeriod {
        case .daily:
            return calendar.startOfDay(for: now)
        case .weekly:
            return calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        case .monthly:
            var components = calendar.dateComponents([.year, .month], from: now)
            components.day = config.resetDayOfMonth
            let resetDate = calendar.date(from: components) ?? now
            if resetDate > now {
                return calendar.date(byAdding: .month, value: -1, to: resetDate) ?? now
            }
            return resetDate
        }
    }
}
