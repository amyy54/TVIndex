import SwiftUI
import TVIndexKit
import UniformTypeIdentifiers

extension UTType {
    static let tvShow = UTType(exportedAs: "com.tvindex.show")
}

struct TVShow: FileDocument {
    static var readableContentTypes: [UTType] { [.tvShow] }

    var package: TVShowPackage

    init() {
        package = TVShowPackage(settings: TVShowSettings(title: nil), title: "Untitled")
    }

    init(configuration: ReadConfiguration) throws {
        package = try TVShowPackage(fileWrapper: configuration.file, indexSeasonData: true)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        try package.fileWrapper(updating: configuration.existingFile)
    }
}
