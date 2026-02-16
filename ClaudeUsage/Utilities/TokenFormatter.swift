import Foundation

enum TokenFormatter {
    static func format(_ count: Int) -> String {
        if count >= 1_000_000_000 {
            let value = Double(count) / 1_000_000_000.0
            return String(format: "%.1fB", value)
        } else if count >= 1_000_000 {
            let value = Double(count) / 1_000_000.0
            return String(format: "%.1fM", value)
        } else if count >= 1_000 {
            let value = Double(count) / 1_000.0
            return String(format: "%.1fK", value)
        }
        return "\(count)"
    }

    static func formatDetailed(_ count: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: count)) ?? "\(count)"
    }

    static func percentage(_ used: Int, of limit: Int) -> Double {
        guard limit > 0 else { return 0 }
        return Double(used) / Double(limit) * 100.0
    }
}
