import Foundation

/// OAuth token data
public struct OAuthTokens: Codable, Sendable {
    public let accessToken: String
    public let refreshToken: String
    public let expiresAt: Date
    public let tokenType: String
    public let scope: String
    
    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case expiresAt = "expires_at"
        case tokenType = "token_type"
        case scope
    }
    
    /// Check if token is expired or expiring soon (5 min buffer)
    public var isExpiringSoon: Bool {
        Date().addingTimeInterval(300) >= expiresAt
    }
    
    /// Check if token is fully expired
    public var isExpired: Bool {
        Date() >= expiresAt
    }
    
    /// Create from OAuth response
    public init(from response: OAuthTokenResponse) {
        self.accessToken = response.accessToken
        self.refreshToken = response.refreshToken
        self.expiresAt = Date().addingTimeInterval(TimeInterval(response.expiresIn))
        self.tokenType = response.tokenType
        self.scope = response.scope
    }
    
    /// Direct initializer
    public init(accessToken: String, refreshToken: String, expiresAt: Date, tokenType: String, scope: String) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.expiresAt = expiresAt
        self.tokenType = tokenType
        self.scope = scope
    }
}

/// OAuth token response from WHOOP API
public struct OAuthTokenResponse: Codable, Sendable {
    public let accessToken: String
    public let refreshToken: String
    public let expiresIn: Int
    public let tokenType: String
    public let scope: String
    
    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case expiresIn = "expires_in"
        case tokenType = "token_type"
        case scope
    }
}

/// OAuth configuration
public struct OAuthConfig: Sendable {
    public let clientId: String
    public let clientSecret: String
    public let redirectUri: String
    
    public static let authURL = URL(string: "https://api.prod.whoop.com/oauth/oauth2/auth")!
    public static let tokenURL = URL(string: "https://api.prod.whoop.com/oauth/oauth2/token")!
    public static let scopes = "read:profile read:body_measurement read:workout read:recovery read:sleep read:cycles offline"
    
    public init(clientId: String, clientSecret: String, redirectUri: String) {
        self.clientId = clientId
        self.clientSecret = clientSecret
        self.redirectUri = redirectUri
    }
    
    /// Load from environment variables
    public static func fromEnvironment() throws -> OAuthConfig {
        guard let clientId = ProcessInfo.processInfo.environment["WHOOP_CLIENT_ID"],
              let clientSecret = ProcessInfo.processInfo.environment["WHOOP_CLIENT_SECRET"],
              let redirectUri = ProcessInfo.processInfo.environment["WHOOP_REDIRECT_URI"] else {
            throw WhoopError.missingCredentials
        }
        return OAuthConfig(clientId: clientId, clientSecret: clientSecret, redirectUri: redirectUri)
    }
}
