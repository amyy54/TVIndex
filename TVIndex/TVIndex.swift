import SwiftUI
import TVIndexKit
import UniformTypeIdentifiers

extension FocusedValues {
    @Entry var document: Binding<TVShow>?
}

struct MenuCommands: Commands {
    @FocusedBinding(\.document) var document
    private func chooseDirectory() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories =  true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = false
        panel.prompt = "Choose"
        panel.message = "Select a directory"

        if panel.runModal() == .OK {
            if panel.url != nil {
                document?.package.settings.remoteMediaLocation = panel.url
                if let newFileWrapper = (try? FileWrapper(url: panel.url!)) {
                    document?.package.seasonInformation = TVShowPackage.fetchSeasonInformation(wrapperInfo: newFileWrapper, watchedEpisodes: document?.package.settings.watchedEpisodes)
                }
            }
        }
    }

    private func chooseMediaApplication() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.application]
        panel.directoryURL = URL(filePath: "/Applications")
        panel.prompt = "Choose"
        panel.message = "Select an application"

        if panel.runModal() == .OK {
            if panel.url != nil {
                do {
                    let bookmarkData = try panel.url!.bookmarkData()
                    UserDefaults.standard.set(bookmarkData, forKey: "preferredMediaApplication")
                } catch {}
            }
        }
    }

    var body: some Commands {
        CommandGroup(after: .appInfo) {
            Button("Preferred Media Application...") {
                chooseMediaApplication()
            }
        }
        CommandGroup(after: .pasteboard) {
            Divider()
            Button("Custom Media Path...") {
                chooseDirectory()
            }
        }
    }
}

@main
struct TVIndex: App {
    var body: some Scene {
        DocumentGroup(newDocument: TVShow()) { file in
            ContentView(tvDocument: file.$document, fileURL: file.fileURL)
                .focusedSceneValue(\.document, file.$document)
        }
        .commands {
            MenuCommands()
        }
    }
}
