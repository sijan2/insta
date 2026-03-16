import Foundation

enum APIError: Error, LocalizedError {
    case noCredentials
    case networkError(Error)
    case httpError(Int)
    case decodingError(Error)
    case rateLimited
    case sessionExpired

    var errorDescription: String? {
        switch self {
        case .noCredentials: return "No session credentials. Please add your cookies in Settings."
        case .networkError(let e): return "Network error: \(e.localizedDescription)"
        case .httpError(let code): return "HTTP error \(code)"
        case .decodingError(let e): return "Failed to parse response: \(e.localizedDescription)"
        case .rateLimited: return "Rate limited. Please wait a moment."
        case .sessionExpired: return "Session expired. Please update your cookies in Settings."
        }
    }
}

class InstagramAPIClient {

    static let shared = InstagramAPIClient()

    private let session: URLSession
    private let baseURL = "https://www.instagram.com"
    private let appId = "936619743392459"

    // Rate limiting: max 30 req/min, min 2s between requests
    private let rateLimitQueue = DispatchQueue(label: "com.instagram-classic.ratelimit")
    private var requestTimestamps: [Date] = []
    private var lastRequestTime: Date = .distantPast
    private let minInterval: TimeInterval = 2.0
    private let maxRequestsPerMinute = 30

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        session = URLSession(configuration: config)
    }

    // MARK: - Request Building

    private func buildRequest(path: String, queryItems: [URLQueryItem]? = nil) throws -> URLRequest {
        guard let credentials = SessionCredentials.current, credentials.isValid else {
            throw APIError.noCredentials
        }

        var components = URLComponents(string: baseURL + path)!
        components.queryItems = queryItems

        var request = URLRequest(url: components.url!)
        request.httpMethod = "GET"
        request.setValue(credentials.cookieHeaderValue(), forHTTPHeaderField: "cookie")
        request.setValue(credentials.csrfToken, forHTTPHeaderField: "x-csrftoken")
        request.setValue(appId, forHTTPHeaderField: "x-ig-app-id")
        request.setValue(credentials.igWwwClaim, forHTTPHeaderField: "x-ig-www-claim")
        request.setValue("XMLHttpRequest", forHTTPHeaderField: "x-requested-with")
        request.setValue("https://www.instagram.com/", forHTTPHeaderField: "referer")
        request.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36", forHTTPHeaderField: "user-agent")
        request.setValue("application/json", forHTTPHeaderField: "accept")
        request.setValue("en-US,en;q=0.9", forHTTPHeaderField: "accept-language")
        return request
    }

    // MARK: - Rate Limiting

    private func checkRateLimit() -> Bool {
        return rateLimitQueue.sync {
            let now = Date()

            // Remove timestamps older than 1 minute
            requestTimestamps = requestTimestamps.filter { now.timeIntervalSince($0) < 60 }

            // Check max requests per minute
            if requestTimestamps.count >= maxRequestsPerMinute {
                return false
            }

            // Check minimum interval
            if now.timeIntervalSince(lastRequestTime) < minInterval {
                return false
            }

            requestTimestamps.append(now)
            lastRequestTime = now
            return true
        }
    }

    // MARK: - Generic Fetch

    func fetch<T: Decodable>(path: String, queryItems: [URLQueryItem]? = nil, completion: @escaping (Result<T, APIError>) -> Void) {
        guard checkRateLimit() else {
            DispatchQueue.main.async { completion(.failure(.rateLimited)) }
            return
        }

        let request: URLRequest
        do {
            request = try buildRequest(path: path, queryItems: queryItems)
        } catch {
            DispatchQueue.main.async { completion(.failure(error as? APIError ?? .noCredentials)) }
            return
        }

        session.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(.failure(.networkError(error))) }
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                DispatchQueue.main.async { completion(.failure(.httpError(0))) }
                return
            }

            if httpResponse.statusCode == 401 || httpResponse.statusCode == 403 {
                DispatchQueue.main.async { completion(.failure(.sessionExpired)) }
                return
            }

            if httpResponse.statusCode == 429 {
                DispatchQueue.main.async { completion(.failure(.rateLimited)) }
                return
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                DispatchQueue.main.async { completion(.failure(.httpError(httpResponse.statusCode))) }
                return
            }

            guard let data = data else {
                DispatchQueue.main.async { completion(.failure(.httpError(0))) }
                return
            }

            do {
                let decoder = JSONDecoder()
                let result = try decoder.decode(T.self, from: data)
                DispatchQueue.main.async { completion(.success(result)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(.decodingError(error))) }
            }
        }.resume()
    }

    // MARK: - Endpoint Methods

    func fetchTimeline(maxId: String? = nil, completion: @escaping (Result<TimelineResponse, APIError>) -> Void) {
        var queryItems: [URLQueryItem] = []
        if let maxId = maxId {
            queryItems.append(URLQueryItem(name: "max_id", value: maxId))
        }
        fetch(path: "/api/v1/feed/timeline/", queryItems: queryItems.isEmpty ? nil : queryItems, completion: completion)
    }

    func fetchExploreGrid(maxId: String? = nil, completion: @escaping (Result<ExploreResponse, APIError>) -> Void) {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "include_fixed_destinations", value: "true")
        ]
        if let maxId = maxId {
            queryItems.append(URLQueryItem(name: "max_id", value: maxId))
        }
        fetch(path: "/api/v1/discover/web/explore_grid/", queryItems: queryItems, completion: completion)
    }

    func fetchUserProfile(username: String, completion: @escaping (Result<UserProfileResponse, APIError>) -> Void) {
        let queryItems = [URLQueryItem(name: "username", value: username)]
        fetch(path: "/api/v1/users/web_profile_info/", queryItems: queryItems, completion: completion)
    }

    func fetchUserFeed(userId: Int64, maxId: String? = nil, completion: @escaping (Result<UserFeedResponse, APIError>) -> Void) {
        var queryItems: [URLQueryItem] = []
        if let maxId = maxId {
            queryItems.append(URLQueryItem(name: "max_id", value: maxId))
        }
        fetch(path: "/api/v1/feed/user/\(userId)/", queryItems: queryItems.isEmpty ? nil : queryItems, completion: completion)
    }

    func fetchComments(mediaId: String, completion: @escaping (Result<CommentsResponse, APIError>) -> Void) {
        fetch(path: "/api/v1/media/\(mediaId)/comments/", completion: completion)
    }

    func verifySession(userId: String, completion: @escaping (Result<Bool, APIError>) -> Void) {
        let path = "/api/v1/users/\(userId)/info/"
        fetch(path: path) { (result: Result<APIUserInfoResponse, APIError>) in
            switch result {
            case .success: completion(.success(true))
            case .failure(let error): completion(.failure(error))
            }
        }
    }
}

// Simple response for session verification
private struct APIUserInfoResponse: Decodable {
    let user: APIUser?
}
