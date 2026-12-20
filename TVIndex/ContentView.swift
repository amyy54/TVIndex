import SwiftUI
import TVIndexKit
import UniformTypeIdentifiers

struct ContentView: View {
    @Binding var tvDocument: TVShow
    var fileURL: URL?

    var customFileURL: URL? {
        return tvDocument.package.settings.remoteMediaLocation ?? fileURL
    }

    private var showTitle: String {
        if fileURL != nil {
            return TVShowPackage.formatTitleYear(fileURL!.lastPathComponent).title
        } else {
            return tvDocument.package.title
        }
    }

    private var showYear: Int? {
        if fileURL != nil {
            return TVShowPackage.formatTitleYear(fileURL!.lastPathComponent).year
        } else {
            return tvDocument.package.year
        }
    }

    private func open(_ episode: Episode) {
        if customFileURL != nil {
            let episode_url = episode.toURL(customFileURL!)

            if FileManager.default.fileExists(atPath: episode_url.path(percentEncoded: false)) {
                var isStale = false
                guard let preferredData = UserDefaults.standard.data(forKey: "preferredMediaApplication"), let applicationURL = try? URL(resolvingBookmarkData: preferredData, bookmarkDataIsStale: &isStale) else {
                    NSWorkspace.shared.open(episode_url)
                    return
                }
                NSWorkspace.shared.open([episode_url], withApplicationAt: applicationURL, configuration: NSWorkspace.OpenConfiguration())
            }
        }
    }

    private func getWatched(_ episode: Episode) -> Bool {
        return tvDocument.package.settings.watchedEpisodes?.contains(episode.name) ?? false
    }

    private func updateWatched(_ episode: Episode) {
        guard let watchedEpisodes = tvDocument.package.settings.watchedEpisodes else {
            tvDocument.package.settings.watchedEpisodes = [episode.name]
            return
        }
        if watchedEpisodes.contains(episode.name) {
            tvDocument.package.settings.watchedEpisodes!.remove(at: watchedEpisodes.firstIndex(of: episode.name)!)
        } else if !watchedEpisodes.contains(episode.name) {
            tvDocument.package.settings.watchedEpisodes!.append(episode.name)
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            VStack(alignment: .leading, spacing: 12) {
                if showYear != nil {
                    Text("\(Text(showTitle).font(.title2).bold()) (\(Text(String(showYear!)).italic()))")
                } else {
                    Text(showTitle).font(.title).bold()
                }
                Divider()
                Button(action: {
                    let panel = NSOpenPanel()
                    panel.title = "Choose BoxArt"
                    panel.prompt = "Choose"
                    panel.allowedContentTypes = [.image]
                    panel.allowsMultipleSelection = false
                    panel.canChooseDirectories = false
                    panel.canChooseFiles = true

                    if panel.runModal() == .OK, let url = panel.url {
                        do {
                            tvDocument.package.coverData = try Data(contentsOf: url)
                            tvDocument.package.settings.coverName = url.lastPathComponent
                        } catch {}
                    }
                }) {
                    if tvDocument.package.coverData != nil, let image = NSImage(data: tvDocument.package.coverData!) {
                        Image(nsImage: image)
                            .resizable()
                            .aspectRatio(2.0 / 3.0, contentMode: .fit)
                    } else {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.quaternary)
                            .aspectRatio(2.0 / 3.0, contentMode: .fit)
                            .overlay { Text("Box Art") }
                    }
                }
                .buttonStyle(.plain)
                Spacer()
            }
            .padding()
            .frame(width: 270)

            Divider()

            if tvDocument.package.seasonInformation != nil {
                List {
                    ForEach(tvDocument.package.seasonInformation!, id: \.self) { season in
                        Section("\(season.name)") {
                            ForEach(season.episodes, id: \.self) { episode in
                                HStack {
                                    Button(action: {
                                        updateWatched(episode)
                                    }) {
                                        Image(systemName: getWatched(episode) ? "checkmark.circle.fill" : "circle")
                                            .foregroundStyle(getWatched(episode) ? .green : .secondary)
                                    }
                                    .buttonStyle(.plain)
                                    Text(episode.name)
                                    Spacer()
                                    Button("Open") { open(episode) }
                                }
                            }
                        }
                    }
                }
                .frame(minWidth: 600, minHeight: 420)
            }
        }
    }
}
