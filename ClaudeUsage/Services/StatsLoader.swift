import Foundation

enum StatsLoaderError: Error, LocalizedError {
    case fileNotFound(String)
    case decodingFailed(Error)

    var errorDescription: String? {
        switch self {
        case .fileNotFound(let path):
            return "Stats file not found at: \(path)"
        case .decodingFailed(let error):
            return "Failed to decode stats: \(error.localizedDescription)"
        }
    }
}

enum StatsLoader {
    static func load(from path: String) throws -> StatsData {
        let expandedPath = NSString(string: path).expandingTildeInPath
        let url = URL(fileURLWithPath: expandedPath)

        guard FileManager.default.fileExists(atPath: expandedPath) else {
            throw StatsLoaderError.fileNotFound(expandedPath)
        }

        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            return try decoder.decode(StatsData.self, from: data)
        } catch let error as DecodingError {
            throw StatsLoaderError.decodingFailed(error)
        }
    }
}
