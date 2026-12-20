import QuickLookThumbnailing
import TVIndexKit

class ThumbnailProvider: QLThumbnailProvider {
    override func provideThumbnail(for request: QLFileThumbnailRequest, _ handler: @escaping (QLThumbnailReply?, Error?) -> Void) {
        do {
            let wrapper = try FileWrapper(url: request.fileURL, options: [])
            let package = try TVShowPackage(fileWrapper: wrapper, indexSeasonData: false)

            guard let coverName = package.settings.coverName else {
                handler(nil, nil)
                return
            }
            let coverURL = request.fileURL.appending(path: coverName)
            handler(QLThumbnailReply(imageFileURL: coverURL), nil)
        } catch {
            handler(nil, error)
        }
    }
}
