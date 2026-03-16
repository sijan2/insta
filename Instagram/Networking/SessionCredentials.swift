import Foundation
import Security

struct SessionCredentials {
    let sessionId: String
    let csrfToken: String
    let dsUserId: String
    let igDid: String
    let mid: String
    let rur: String
    let igWwwClaim: String

    private static let service = "com.experiment.instagram-classic.session"
    private static let account = "session-credentials"

    // MARK: - Cookie Header

    func cookieHeaderValue() -> String {
        return [
            "sessionid=\(sessionId)",
            "csrftoken=\(csrfToken)",
            "ds_user_id=\(dsUserId)",
            "ig_did=\(igDid)",
            "mid=\(mid)",
            "rur=\(rur)"
        ].joined(separator: "; ")
    }

    // MARK: - Parse from raw cookie string

    init(fromRawCookieString cookieString: String, igWwwClaim: String) {
        var fields: [String: String] = [:]
        let pairs = cookieString.components(separatedBy: ";")
        for pair in pairs {
            let trimmed = pair.trimmingCharacters(in: .whitespaces)
            let parts = trimmed.split(separator: "=", maxSplits: 1)
            if parts.count == 2 {
                fields[String(parts[0]).lowercased()] = String(parts[1])
            }
        }
        self.sessionId = fields["sessionid"] ?? ""
        self.csrfToken = fields["csrftoken"] ?? ""
        self.dsUserId = fields["ds_user_id"] ?? ""
        self.igDid = fields["ig_did"] ?? ""
        self.mid = fields["mid"] ?? ""
        self.rur = fields["rur"] ?? ""
        self.igWwwClaim = igWwwClaim
    }

    init(sessionId: String, csrfToken: String, dsUserId: String, igDid: String, mid: String, rur: String, igWwwClaim: String) {
        self.sessionId = sessionId
        self.csrfToken = csrfToken
        self.dsUserId = dsUserId
        self.igDid = igDid
        self.mid = mid
        self.rur = rur
        self.igWwwClaim = igWwwClaim
    }

    var isValid: Bool {
        return !sessionId.isEmpty && !csrfToken.isEmpty && !dsUserId.isEmpty
    }

    // MARK: - Keychain Storage

    static var current: SessionCredentials? {
        get { return load() }
        set {
            if let creds = newValue {
                save(creds)
            } else {
                delete()
            }
        }
    }

    private func toJSON() -> Data? {
        let dict: [String: String] = [
            "sessionId": sessionId,
            "csrfToken": csrfToken,
            "dsUserId": dsUserId,
            "igDid": igDid,
            "mid": mid,
            "rur": rur,
            "igWwwClaim": igWwwClaim
        ]
        return try? JSONSerialization.data(withJSONObject: dict)
    }

    private static func fromJSON(_ data: Data) -> SessionCredentials? {
        guard let dict = try? JSONSerialization.jsonObject(with: data) as? [String: String] else { return nil }
        return SessionCredentials(
            sessionId: dict["sessionId"] ?? "",
            csrfToken: dict["csrfToken"] ?? "",
            dsUserId: dict["dsUserId"] ?? "",
            igDid: dict["igDid"] ?? "",
            mid: dict["mid"] ?? "",
            rur: dict["rur"] ?? "",
            igWwwClaim: dict["igWwwClaim"] ?? ""
        )
    }

    private static func save(_ credentials: SessionCredentials) {
        guard let data = credentials.toJSON() else { return }
        delete()
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data
        ]
        SecItemAdd(query as CFDictionary, nil)
    }

    private static func load() -> SessionCredentials? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else { return nil }
        return fromJSON(data)
    }

    private static func delete() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}
