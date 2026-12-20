import Foundation

public struct Episode: Sendable, Hashable {
    public let name: String
    public let path: String

    public init(name: String, path: String, watched: Bool = false) {
        self.name = name
        self.path = path
    }

    public func toURL(_ documentURL: URL) -> URL {
        return documentURL.appending(path: path, directoryHint: .notDirectory)
    }
}

public struct Season: Sendable, Hashable {
    public let name: String
    public var episodes: [Episode]

    public init(name: String, episodes: [Episode]) {
        self.name = name
        self.episodes = episodes
    }
}
