import Foundation
import Logging
#if canImport(AppKit)
import AppKit
#endif

/// OAuth manager for WHOOP authentication
public actor OAuthManager {
    private let keychain: KeychainStore
    private let config: OAuthConfig
    private let logger: Logger
    
    public init(config: OAuthConfig, keychain: KeychainStore = KeychainStore(), logger: Logger = Logger(label: "OAuthManager")) {
        self.config = config
        self.keychain = keychain
        self.logger = logger
    }
    
    /// Convenience initializer from environment
    public init() throws {
        self.config = try OAuthConfig.fromEnvironment()
        self.keychain = KeychainStore()
        self.logger = Logger(label: "OAuthManager")
    }
    
    // MARK: - Public API
    
    /// Get a valid access token, refreshing if needed
    public func getValidAccessToken() async throws -> String {
        guard let tokens = try await keychain.loadTokens() else {
            throw WhoopError.notAuthenticated
        }
        
        if tokens.isExpiringSoon {
            let newTokens = try await refreshTokens(tokens)
            return newTokens.accessToken
        }
        
        return tokens.accessToken
    }
    
    /// Check if user is authenticated
    public func isAuthenticated() async -> Bool {
        guard let tokens = try? await keychain.loadTokens() else { return false }
        return !tokens.isExpired
    }
    
    /// Get token status
    public func getStatus() async throws -> AuthStatus {
        guard let tokens = try await keychain.loadTokens() else {
            return AuthStatus(authenticated: false, expiresAt: nil)
        }
        return AuthStatus(authenticated: !tokens.isExpired, expiresAt: tokens.expiresAt)
    }
    
    /// Start OAuth login flow
    public func login() async throws {
        let state = generateState()
        let authURL = try buildAuthURL(state: state)
        
        // Start callback server
        let server = CallbackServer(port: extractPort(from: config.redirectUri))
        
        // Open browser
        #if canImport(AppKit)
        NSWorkspace.shared.open(authURL)
        #endif
        
        logger.info("Opening browser for authorization")
        logger.info("Authorization URL: \(authURL.absoluteString)")
        logger.info("Waiting for authorization callback...")
        
        // Wait for callback
        let (code, returnedState) = try await server.waitForCallback()
        
        guard returnedState == state else {
            throw WhoopError.stateMismatch
        }
        
        // Exchange code for tokens
        let tokens = try await exchangeCodeForTokens(code: code)
        try await keychain.saveTokens(tokens)
        
        logger.info("Authentication successful")
    }
    
    /// Logout - clear tokens
    public func logout() async throws {
        try await keychain.clearTokens()
        logger.info("Logged out successfully")
    }
    
    // MARK: - Private Methods
    
    private func buildAuthURL(state: String) throws -> URL {
        guard var components = URLComponents(url: OAuthConfig.authURL, resolvingAgainstBaseURL: false) else {
            throw WhoopError.serverError("Failed to construct auth URL components")
        }
        components.queryItems = [
            URLQueryItem(name: "client_id", value: config.clientId),
            URLQueryItem(name: "redirect_uri", value: config.redirectUri),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: OAuthConfig.scopes),
            URLQueryItem(name: "state", value: state)
        ]
        guard let url = components.url else {
            throw WhoopError.serverError("Failed to construct auth URL")
        }
        return url
    }
    
    private func exchangeCodeForTokens(code: String) async throws -> OAuthTokens {
        var request = URLRequest(url: OAuthConfig.tokenURL)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = [
            "grant_type": "authorization_code",
            "code": code,
            "redirect_uri": config.redirectUri,
            "client_id": config.clientId,
            "client_secret": config.clientSecret
        ]
        request.httpBody = body.map { "\($0.key)=\($0.value)" }.joined(separator: "&").data(using: .utf8)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw WhoopError.tokenExchangeFailed
        }
        
        let tokenResponse = try JSONDecoder().decode(OAuthTokenResponse.self, from: data)
        return OAuthTokens(from: tokenResponse)
    }
    
    private func refreshTokens(_ tokens: OAuthTokens) async throws -> OAuthTokens {
        var request = URLRequest(url: OAuthConfig.tokenURL)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = [
            "grant_type": "refresh_token",
            "refresh_token": tokens.refreshToken,
            "client_id": config.clientId,
            "client_secret": config.clientSecret
        ]
        request.httpBody = body.map { "\($0.key)=\($0.value)" }.joined(separator: "&").data(using: .utf8)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw WhoopError.tokenRefreshFailed
        }
        
        let tokenResponse = try JSONDecoder().decode(OAuthTokenResponse.self, from: data)
        let newTokens = OAuthTokens(from: tokenResponse)
        try await keychain.saveTokens(newTokens)
        return newTokens
    }
    
    private func generateState() -> String {
        let bytes = (0..<16).map { _ in UInt8.random(in: 0...255) }
        return bytes.map { String(format: "%02x", $0) }.joined()
    }
    
    private func extractPort(from uri: String) -> Int {
        URL(string: uri)?.port ?? 8000
    }
}

/// Authentication status
public struct AuthStatus: Sendable {
    public let authenticated: Bool
    public let expiresAt: Date?

    public var expiresIn: TimeInterval? {
        guard let expiresAt else { return nil }
        return expiresAt.timeIntervalSinceNow
    }

    /// Formatted status description for CLI/MCP output
    public var formattedDescription: String {
        if authenticated {
            var result = "Authenticated (auto-refreshing)\n"
            if let expiresIn {
                let minutes = Int(expiresIn / 60)
                if minutes > 0 {
                    result += "   Access token: \(minutes)min remaining\n"
                } else {
                    result += "   Access token: refreshing on next request\n"
                }
            }
            result += "   Refresh token: valid (no manual re-auth needed)"
            return result
        } else {
            return "Not authenticated\n   Run: whoop auth login"
        }
    }
}
