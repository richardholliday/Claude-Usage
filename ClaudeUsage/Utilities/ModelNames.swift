import Foundation

enum ModelNames {
    static func displayName(for modelId: String) -> String {
        let id = modelId.lowercased()
        if id.contains("opus-4-6") { return "Opus 4.6" }
        if id.contains("opus-4-5") { return "Opus 4.5" }
        if id.contains("opus") { return "Opus" }
        if id.contains("sonnet-4-5") { return "Sonnet 4.5" }
        if id.contains("sonnet") { return "Sonnet" }
        if id.contains("haiku-4-5") { return "Haiku 4.5" }
        if id.contains("haiku") { return "Haiku" }
        return modelId
    }

    static func sfSymbol(for modelId: String) -> String {
        let id = modelId.lowercased()
        if id.contains("opus") { return "diamond.fill" }
        if id.contains("sonnet") { return "hexagon.fill" }
        if id.contains("haiku") { return "triangle.fill" }
        return "circle.fill"
    }

    static func modelFamily(for modelId: String) -> String {
        let id = modelId.lowercased()
        if id.contains("opus") { return "opus" }
        if id.contains("sonnet") { return "sonnet" }
        if id.contains("haiku") { return "haiku" }
        return "other"
    }

    static func sortOrder(for modelId: String) -> Int {
        let id = modelId.lowercased()
        if id.contains("opus") { return 0 }
        if id.contains("sonnet") { return 1 }
        if id.contains("haiku") { return 2 }
        return 3
    }
}
