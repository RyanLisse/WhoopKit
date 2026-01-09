import Foundation

/// WHOOP API errors
public enum WhoopError: Error, LocalizedError, Sendable {
    case notAuthenticated
    case missingCredentials
    case tokenExchangeFailed
    case tokenRefreshFailed
    case stateMismatch
    case invalidCallback
    case serverError(String)
    case apiError(Int, String)
    case keychainError(OSStatus)
    case networkError(String)
    case decodingError(String)
    
    public var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "Not authenticated. Run: whoop auth login"
        case .missingCredentials:
            return "Missing WHOOP_CLIENT_ID, WHOOP_CLIENT_SECRET, or WHOOP_REDIRECT_URI"
        case .tokenExchangeFailed:
            return "Failed to exchange authorization code for tokens"
        case .tokenRefreshFailed:
            return "Failed to refresh access token. Please login again."
        case .stateMismatch:
            return "OAuth state mismatch - possible CSRF attack"
        case .invalidCallback:
            return "Invalid OAuth callback received"
        case .serverError(let msg):
            return "Server error: \(msg)"
        case .apiError(let status, let msg):
            return "API error (\(status)): \(msg)"
        case .keychainError(let status):
            return "Keychain error: \(status)"
        case .networkError(let msg):
            return "Network error: \(msg)"
        case .decodingError(let msg):
            return "Failed to decode response: \(msg)"
        }
    }
}
