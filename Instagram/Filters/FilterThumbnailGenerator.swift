import UIKit
import CoreImage

final class FilterThumbnailGenerator {

    static let shared = FilterThumbnailGenerator()

    private var thumbnailCache: [String: UIImage] = [:]
    private let cacheLock = NSLock()
    private let thumbnailSize = CGSize(width: 80, height: 80)
    private let queue = DispatchQueue(label: "com.instagram.filterThumbnails", qos: .userInitiated)

    private init() {}

    /// Generates a thumbnail for a single filter applied to the given image.
    func generateThumbnail(for filter: InstagramFilterType, from sourceImage: UIImage, completion: @escaping (InstagramFilterType, UIImage) -> Void) {
        let cacheKey = "\(filter.rawValue)_\(sourceImage.hash)"
        if let cached = cachedThumbnail(forKey: cacheKey) {
            completion(filter, cached)
            return
        }

        queue.async { [weak self] in
            guard let self = self else { return }

            let thumb = self.createSquareThumbnail(from: sourceImage)
            let filtered = InstagramFilter.shared.applyToUIImage(filter: filter, to: thumb)

            self.storeThumbnail(filtered, forKey: cacheKey)

            DispatchQueue.main.async {
                completion(filter, filtered)
            }
        }
    }

    /// Generates thumbnails for ALL filters and calls back as each completes.
    func generateAllThumbnails(from sourceImage: UIImage, progress: @escaping (InstagramFilterType, UIImage) -> Void, completion: @escaping () -> Void) {
        let thumb = createSquareThumbnail(from: sourceImage)
        let group = DispatchGroup()

        for filter in InstagramFilterType.allCases {
            group.enter()
            let cacheKey = "\(filter.rawValue)_\(sourceImage.hash)"
            if let cached = cachedThumbnail(forKey: cacheKey) {
                DispatchQueue.main.async {
                    progress(filter, cached)
                }
                group.leave()
                continue
            }

            queue.async { [weak self] in
                guard let self = self else {
                    group.leave()
                    return
                }
                let filtered = InstagramFilter.shared.applyToUIImage(filter: filter, to: thumb)
                self.storeThumbnail(filtered, forKey: cacheKey)

                DispatchQueue.main.async {
                    progress(filter, filtered)
                    group.leave()
                }
            }
        }

        group.notify(queue: .main) {
            completion()
        }
    }

    /// Clears the thumbnail cache (call when the source image changes).
    func clearCache() {
        cacheLock.lock()
        thumbnailCache.removeAll()
        cacheLock.unlock()
    }

    // MARK: - Private

    private func cachedThumbnail(forKey key: String) -> UIImage? {
        cacheLock.lock()
        let image = thumbnailCache[key]
        cacheLock.unlock()
        return image
    }

    private func storeThumbnail(_ image: UIImage, forKey key: String) {
        cacheLock.lock()
        thumbnailCache[key] = image
        cacheLock.unlock()
    }

    private func createSquareThumbnail(from image: UIImage) -> UIImage {
        let size = thumbnailSize
        let shortSide = min(image.size.width, image.size.height)
        let cropRect = CGRect(
            x: (image.size.width - shortSide) / 2,
            y: (image.size.height - shortSide) / 2,
            width: shortSide,
            height: shortSide
        )

        guard let cgImage = image.cgImage else { return image }

        let scale = cgImage.width > 0 ? CGFloat(cgImage.width) / image.size.width : 1.0
        let pixelCropRect = CGRect(
            x: cropRect.origin.x * scale,
            y: cropRect.origin.y * scale,
            width: cropRect.width * scale,
            height: cropRect.height * scale
        )

        guard let croppedCG = cgImage.cropping(to: pixelCropRect) else { return image }

        UIGraphicsBeginImageContextWithOptions(size, true, 1.0)
        UIImage(cgImage: croppedCG).draw(in: CGRect(origin: .zero, size: size))
        let thumbnail = UIGraphicsGetImageFromCurrentImageContext() ?? image
        UIGraphicsEndImageContext()

        return thumbnail
    }
}
