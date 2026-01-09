import Foundation
import Security

/// Keychain-based token storage for secure persistence
public actor KeychainStore {
    private let service = "com.ryanlisse.whoopkit"
    private let tokenAccount = "oauth-tokens"
    private let configAccount = "oauth-config"
    
    public init() {}
    
    // MARK: - Token Storage
    
    /// Save OAuth tokens to Keychain
    public func saveTokens(_ tokens: OAuthTokens) throws {
        let data = try JSONEncoder().encode(tokens)
        try save(data: data, account: tokenAccount)
    }
    
    /// Load OAuth tokens from Keychain
    public func loadTokens() throws -> OAuthTokens? {
        guard let data = try load(account: tokenAccount) else { return nil }
        return try JSONDecoder().decode(OAuthTokens.self, from: data)
    }
    
    /// Clear OAuth tokens from Keychain
    public func clearTokens() throws {
        try delete(account: tokenAccount)
    }
    
    // MARK: - Config Storage (optional)
    
    /// Save OAuth config to Keychain (for portability)
    public func saveConfig(_ config: OAuthConfig) throws {
        let data = try JSONEncoder().encode(ConfigData(config))
        try save(data: data, account: configAccount)
    }
    
    /// Load OAuth config from Keychain
    public func loadConfig() throws -> OAuthConfig? {
        guard let data = try load(account: configAccount) else { return nil }
        let configData = try JSONDecoder().decode(ConfigData.self, from: data)
        return configData.toConfig()
    }
    
    // MARK: - Private Keychain Operations
    
    private func save(data: Data, account: String) throws {
        // Delete existing item first
        try? delete(account: account)
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw WhoopError.keychainError(status)
        }
    }
    
    private func load(account: String) throws -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status == errSecItemNotFound {
            return nil
        }
        
        guard status == errSecSuccess else {
            throw WhoopError.keychainError(status)
        }
        
        return result as? Data
    }
    
    private func delete(account: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw WhoopError.keychainError(status)
        }
    }
}

// Helper for storing OAuthConfig
private struct ConfigData: Codable {
    let clientId: String
    let clientSecret: String
    let redirectUri: String
    
    init(_ config: OAuthConfig) {
        self.clientId = config.clientId
        self.clientSecret = config.clientSecret
        self.redirectUri = config.redirectUri
    }
    
    func toConfig() -> OAuthConfig {
        OAuthConfig(clientId: clientId, clientSecret: clientSecret, redirectUri: redirectUri)
    }
}
