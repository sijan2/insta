import UIKit
import ImageIO
import CommonCrypto

class ImageLoader {

    static let shared = ImageLoader()

    private let memoryCache = NSCache<NSString, UIImage>()
    private let diskCacheURL: URL
    private let ioQueue = DispatchQueue(label: "com.instagram-classic.imageloader", qos: .userInitiated, attributes: .concurrent)
    private let session: URLSession
    private let stateLock = NSLock()

    private var activeTasks: [UUID: URLSessionDataTask] = [:]
    private var protectedHosts: [String: Date] = [:]
    private let protectedHostTTL: TimeInterval = 5 * 60

    private init() {
        let cacheDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        diskCacheURL = cacheDir.appendingPathComponent("ImageCache")
        try? FileManager.default.createDirectory(at: diskCacheURL, withIntermediateDirectories: true)

        memoryCache.countLimit = 100
        memoryCache.totalCostLimit = 50 * 1024 * 1024 // 50MB

        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 60
        configuration.httpShouldSetCookies = true
        configuration.httpCookieAcceptPolicy = .always
        configuration.httpCookieStorage = HTTPCookieStorage.shared
        configuration.httpMaximumConnectionsPerHost = 6
        session = URLSession(configuration: configuration)
    }

    // MARK: - Public API

    @discardableResult
    func loadImage(from rawURLString: String, completion: @escaping (UUID, UIImage?) -> Void) -> UUID {
        let taskId = UUID()

        guard let url = normalizedURL(from: rawURLString) else {
            DispatchQueue.main.async { completion(taskId, nil) }
            return taskId
        }

        if isHostTemporarilyProtected(url) {
            DispatchQueue.main.async { completion(taskId, nil) }
            return taskId
        }

        let cacheKey = url.absoluteString as NSString

        if let cached = memoryCache.object(forKey: cacheKey) {
            DispatchQueue.main.async { completion(taskId, cached) }
            return taskId
        }

        let diskKey = sha256(url.absoluteString)
        let diskPath = diskCacheURL.appendingPathComponent(diskKey)

        ioQueue.async { [weak self] in
            guard let self = self else { return }

            if let data = try? Data(contentsOf: diskPath),
               data.count > 100,
               let image = self.decodeImage(from: data) {
                self.memoryCache.setObject(image, forKey: cacheKey, cost: data.count)
                DispatchQueue.main.async { completion(taskId, image) }
                return
            }

            self.downloadImage(
                from: url,
                cacheKey: cacheKey,
                diskPath: diskPath,
                taskId: taskId,
                completion: completion
            )
        }

        return taskId
    }

    func cancelLoad(_ taskId: UUID) {
        stateLock.lock()
        let task = activeTasks.removeValue(forKey: taskId)
        stateLock.unlock()
        task?.cancel()
    }

    // MARK: - Download Flow

    private func downloadImage(
        from url: URL,
        cacheKey: NSString,
        diskPath: URL,
        taskId: UUID,
        completion: @escaping (UUID, UIImage?) -> Void
    ) {
        var request = makeImageRequest(for: url)
        if let cookieHeader = cookieHeaderValue(for: url) {
            request.setValue(cookieHeader, forHTTPHeaderField: "Cookie")
        }

        let task = session.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }

            self.removeActiveTask(taskId)

            if let nsError = error as NSError?, nsError.code == NSURLErrorCancelled {
                return
            }

            if let data = data,
               let image = self.decodedImage(from: data, response: response) {
                self.cache(image: image, data: data, cacheKey: cacheKey, diskPath: diskPath)
                DispatchQueue.main.async { completion(taskId, image) }
                return
            }

            if self.isProtectedHostResponse(response: response, data: data, url: url) {
                self.markProtectedHost(url)
            }

            DispatchQueue.main.async { completion(taskId, nil) }
        }

        stateLock.lock()
        activeTasks[taskId] = task
        stateLock.unlock()
        task.resume()
    }

    // MARK: - Helpers

    private func makeImageRequest(for url: URL) -> URLRequest {
        var request = URLRequest(url: url)
        request.setValue(
            "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1",
            forHTTPHeaderField: "User-Agent"
        )
        request.setValue(
            "image/jpeg,image/png,image/*;q=0.8,*/*;q=0.5",
            forHTTPHeaderField: "Accept"
        )
        request.setValue("en-US,en;q=0.9", forHTTPHeaderField: "Accept-Language")

        if let host = url.host?.lowercased(),
           host.contains("midjourney.com") || host.contains("mj.run") {
            request.setValue("https://www.midjourney.com/", forHTTPHeaderField: "Referer")
        }

        return request
    }

    private func normalizedURL(from rawURLString: String) -> URL? {
        let trimmed = rawURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let withScheme: String
        if trimmed.contains("://") {
            withScheme = trimmed
        } else {
            withScheme = "https://\(trimmed)"
        }

        if let directURL = URL(string: withScheme),
           directURL.scheme?.hasPrefix("http") == true {
            return directURL
        }

        let allowed = CharacterSet.urlFragmentAllowed.union(.urlQueryAllowed)
        guard let encoded = withScheme.addingPercentEncoding(withAllowedCharacters: allowed) else {
            return nil
        }
        return URL(string: encoded)
    }

    private func decodedImage(from data: Data, response: URLResponse?) -> UIImage? {
        if let httpResponse = response as? HTTPURLResponse {
            let contentType = (httpResponse.value(forHTTPHeaderField: "Content-Type") ?? "").lowercased()
            guard contentType.isEmpty || contentType.hasPrefix("image/") else {
                return nil
            }
        }

        return decodeImage(from: data)
    }

    private func decodeImage(from data: Data) -> UIImage? {
        if let image = UIImage(data: data) {
            return image
        }

        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            return nil
        }

        return UIImage(cgImage: cgImage)
    }

    private func cache(image: UIImage, data: Data, cacheKey: NSString, diskPath: URL) {
        memoryCache.setObject(image, forKey: cacheKey, cost: data.count)
        ioQueue.async(flags: .barrier) {
            try? data.write(to: diskPath, options: .atomic)
        }
    }

    private func isProtectedHostResponse(response: URLResponse?, data: Data?, url: URL) -> Bool {
        let htmlSnippet = htmlSnippet(from: data)
        let host = url.host?.lowercased() ?? ""

        if let httpResponse = response as? HTTPURLResponse {
            let contentType = (httpResponse.value(forHTTPHeaderField: "Content-Type") ?? "").lowercased()
            let challengeHeader = (httpResponse.value(forHTTPHeaderField: "cf-mitigated") ?? "").lowercased()

            if challengeHeader == "challenge" {
                return true
            }

            if httpResponse.statusCode == 403 && contentType.contains("text/html") {
                return true
            }

            if contentType.contains("text/html"),
               (htmlSnippet.contains("cloudflare") || htmlSnippet.contains("just a moment")) {
                return true
            }
        }

        return (host.contains("midjourney.com") || host.contains("mj.run")) &&
            (htmlSnippet.contains("cloudflare") || htmlSnippet.contains("just a moment"))
    }

    private func htmlSnippet(from data: Data?) -> String {
        guard let data = data, !data.isEmpty else { return "" }
        return String(decoding: data.prefix(2048), as: UTF8.self).lowercased()
    }

    private func isHostTemporarilyProtected(_ url: URL) -> Bool {
        purgeExpiredProtectedHosts()
        guard let key = protectionKey(for: url.host) else { return false }

        stateLock.lock()
        let protectedUntil = protectedHosts[key]
        stateLock.unlock()

        return protectedUntil != nil
    }

    private func markProtectedHost(_ url: URL) {
        guard let key = protectionKey(for: url.host) else { return }
        let expiresAt = Date().addingTimeInterval(protectedHostTTL)

        stateLock.lock()
        protectedHosts[key] = expiresAt
        stateLock.unlock()
    }

    private func purgeExpiredProtectedHosts() {
        let now = Date()
        stateLock.lock()
        protectedHosts = protectedHosts.filter { $0.value > now }
        stateLock.unlock()
    }

    private func protectionKey(for host: String?) -> String? {
        guard let host = host?.lowercased() else { return nil }
        let parts = host.split(separator: ".")
        if parts.count >= 2 {
            return parts.suffix(2).joined(separator: ".")
        }
        return host
    }

    private func cookieHeaderValue(for url: URL) -> String? {
        guard let cookies = HTTPCookieStorage.shared.cookies(for: url),
              !cookies.isEmpty else {
            return nil
        }
        return HTTPCookie.requestHeaderFields(with: cookies)["Cookie"]
    }

    private func removeActiveTask(_ taskId: UUID) {
        stateLock.lock()
        activeTasks.removeValue(forKey: taskId)
        stateLock.unlock()
    }

    private func sha256(_ string: String) -> String {
        let data = Data(string.utf8)
        var hash = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        data.withUnsafeBytes { buffer in
            _ = CC_SHA256(buffer.baseAddress, CC_LONG(data.count), &hash)
        }
        return hash.map { String(format: "%02x", $0) }.joined()
    }
}
