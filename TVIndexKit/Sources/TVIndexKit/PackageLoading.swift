import Foundation
import UniformTypeIdentifiers

public nonisolated struct TVShowSettings: Codable, Sendable {
    public var coverName: String?
    public var watchedEpisodes: [String]?
    public var remoteMediaLocation: URL?

    public init(title: String?, coverName: String? = nil, watchedEpisodes: [String]? = nil, remoteMediaLocation: URL? = nil) {
        self.coverName = coverName
        self.watchedEpisodes = watchedEpisodes
        self.remoteMediaLocation = remoteMediaLocation
    }
}

public nonisolated struct TVShowPackage: Sendable {
    static let plistName = "Info.plist"
    static let coverCandidates = ["cover.png", "cover.jpg", "cover.jpeg"]

    public var settings: TVShowSettings
    public var title: String
    public var year: Int?
    public var coverData: Data?
    public var seasonInformation: [Season]?

    public init(settings: TVShowSettings, title: String, year: Int? = nil, coverData: Data? = nil, seasonInformation: [Season]? = nil) {
        self.settings = settings
        self.title = title
        self.year = year
        self.coverData = coverData
        self.seasonInformation = seasonInformation
    }

    public init(fileWrapper: FileWrapper, indexSeasonData: Bool = false) throws {
        guard fileWrapper.isDirectory,
              let children = fileWrapper.fileWrappers
        else {
            throw CocoaError(.fileReadCorruptFile)
        }

        // Check for Info.plist

        if let plistData = children[Self.plistName]?.regularFileContents {
            do {
                settings = try PropertyListDecoder().decode(TVShowSettings.self, from: plistData)
            } catch {
                throw CocoaError(.fileReadCorruptFile, userInfo: [NSUnderlyingErrorKey: error])
            }
        } else if let dirName = fileWrapper.filename {
            settings = TVShowSettings(title: (dirName as NSString).deletingPathExtension)
        } else {
            throw CocoaError(.fileReadCorruptFile)
        }

        // Get title/year for show

        title = "[Placeholder]"
        if let documentName = fileWrapper.filename {
            (title, year) = TVShowPackage.formatTitleYear(documentName)
        }

        // Check for cover image

        let candidates = [settings.coverName].compactMap { $0 } + Self.coverCandidates
        for name in candidates {
            if let data = children[name]?.regularFileContents {
                settings.coverName = name
                coverData = data
                break
            }
        }

        // Get Season listings

        if indexSeasonData {
            var customFileWrapper = fileWrapper
            if settings.remoteMediaLocation != nil {
                customFileWrapper = (try? FileWrapper(url: settings.remoteMediaLocation!)) ?? fileWrapper
            }
            seasonInformation = TVShowPackage.fetchSeasonInformation(wrapperInfo: customFileWrapper, watchedEpisodes: settings.watchedEpisodes)
        }
    }

    public func fileWrapper(updating existing: FileWrapper?) throws -> FileWrapper {
        let root = existing ?? FileWrapper(directoryWithFileWrappers: [:])

        let encoder = PropertyListEncoder()
        encoder.outputFormat = .xml
        try Self.replace(Self.plistName, with: encoder.encode(settings), in: root)

        for name in Self.coverCandidates where name != settings.coverName {
            if let stale = root.fileWrappers?[name] { root.removeFileWrapper(stale) }
        }

        if let name = settings.coverName, let data = coverData {
            Self.replace(name, with: data, in: root)
        } else if let name = settings.coverName, let old = root.fileWrappers?[name] {
            root.removeFileWrapper(old)
        }

        return root
    }

    public static func fetchSeasonInformation(wrapperInfo: FileWrapper, watchedEpisodes: [String]? = nil) -> [Season] {
        guard let children = wrapperInfo.fileWrappers else {
            return []
        }
        var tmpSeasonInformation: [Season] = []
        for (name, wrapper) in children where wrapper.isDirectory {
            if name.hasPrefix("Season") {
                var episode_lst: [Episode] = []
                let files = (wrapper.fileWrappers ?? [:]).filter { $0.value.isRegularFile && TVShowPackage.isMediaFile($0.key) }
                for (episode_file_name, _) in files {
                    episode_lst.append(Episode(name: (episode_file_name as NSString).deletingPathExtension, path: "\(name)/\(episode_file_name)", watched: watchedEpisodes?.contains(episode_file_name) ?? false))
                }

                tmpSeasonInformation.append(Season(name: name, episodes: episode_lst.sorted { $0.name.lowercased() < $1.name.lowercased() }))
            }
        }
         return tmpSeasonInformation.sorted { $0.name.lowercased() < $1.name.lowercased() }
    }

    public static func formatTitleYear(_ fileName: String) -> (title: String, year: Int?) {
        let inputTitle = (fileName as NSString).deletingPathExtension.trimmingCharacters(in: .whitespaces)
        if let match = inputTitle.wholeMatch(of: /(?<title>.+?)(?:\s*\((?<year>\d{4})\))?/) {
            return (String(match.title), match.year.flatMap { Int($0) })
        } else {
            return (inputTitle, nil)
        }
    }

    private static func replace(_ name: String, with data: Data, in root: FileWrapper) {
        if let old = root.fileWrappers?[name] {
            if old.regularFileContents == data { return }
            root.removeFileWrapper(old)
        }
        root.addRegularFile(withContents: data, preferredFilename: name)
    }

    private static func isMediaFile(_ name: String) -> Bool {
        let fileType = UTType(filenameExtension: (name as NSString).pathExtension)
        return fileType?.conforms(to: .movie) ?? false
    }
}
