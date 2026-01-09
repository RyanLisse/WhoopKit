import Foundation
import Logging

/// WHOOP API client
public actor WhoopClient {
    private static let baseURL = URL(string: "https://api.prod.whoop.com/developer/v2")!
    private nonisolated(unsafe) static let iso8601Formatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()
    private static let sharedDecoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()
    
    private let authManager: OAuthManager
    private let logger: Logger
    
    public init(authManager: OAuthManager, logger: Logger = Logger(label: "WhoopClient")) {
        self.authManager = authManager
        self.logger = logger
    }
    
    /// Convenience initializer
    public init() throws {
        self.authManager = try OAuthManager()
        self.logger = Logger(label: "WhoopClient")
    }
    
    // MARK: - API Methods
    
    /// Get user profile
    public func getProfile() async throws -> Profile {
        return try await get(endpoint: "user/profile/basic")
    }
    
    /// Get body measurements
    public func getBody() async throws -> Body {
        return try await get(endpoint: "user/measurement/body")
    }
    
    /// Get recovery data
    public func getRecovery(start: Date? = nil, end: Date? = nil, limit: Int = 25) async throws -> [Recovery] {
        let response: PaginatedResponse<Recovery> = try await get(
            endpoint: "recovery",
            queryItems: buildDateQuery(start: start, end: end, limit: limit)
        )
        return response.records
    }
    
    /// Get sleep data
    public func getSleep(start: Date? = nil, end: Date? = nil, limit: Int = 25) async throws -> [Sleep] {
        let response: PaginatedResponse<Sleep> = try await get(
            endpoint: "activity/sleep",
            queryItems: buildDateQuery(start: start, end: end, limit: limit)
        )
        return response.records
    }
    
    /// Get workout data
    public func getWorkouts(start: Date? = nil, end: Date? = nil, limit: Int = 25) async throws -> [Workout] {
        let response: PaginatedResponse<Workout> = try await get(
            endpoint: "activity/workout",
            queryItems: buildDateQuery(start: start, end: end, limit: limit)
        )
        return response.records
    }
    
    /// Get cycle data
    public func getCycles(start: Date? = nil, end: Date? = nil, limit: Int = 25) async throws -> [Cycle] {
        let response: PaginatedResponse<Cycle> = try await get(
            endpoint: "cycle",
            queryItems: buildDateQuery(start: start, end: end, limit: limit)
        )
        return response.records
    }
    
    /// Get summary for a specific date
    public func getSummary(date: Date = Date()) async throws -> HealthSummary {
        let (start, end) = DateFormatting.dayRange(for: date)
        
        async let recovery = getRecovery(start: start, end: end, limit: 1)
        async let sleep = getSleep(start: start, end: end, limit: 1)
        async let cycles = getCycles(start: start, end: end, limit: 1)
        
        let (recoveryData, sleepData, cycleData) = try await (recovery, sleep, cycles)
        
        return HealthSummary(
            date: date,
            recovery: recoveryData.first,
            sleep: sleepData.first,
            cycle: cycleData.first
        )
    }
    
    // MARK: - Private Methods
    
    private func get<T: Decodable>(endpoint: String, queryItems: [URLQueryItem] = []) async throws -> T {
        let accessToken = try await authManager.getValidAccessToken()
        
        guard var components = URLComponents(url: Self.baseURL.appendingPathComponent(endpoint), resolvingAgainstBaseURL: false) else {
            throw WhoopError.networkError("Failed to construct URL for endpoint: \(endpoint)")
        }
        
        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }
        
        guard let url = components.url else {
            throw WhoopError.networkError("Failed to construct URL with query items")
        }
        
        var request = URLRequest(url: url)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        logger.debug("GET \(endpoint)")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw WhoopError.networkError("Invalid response")
        }
        
        guard httpResponse.statusCode == 200 else {
            let body = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw WhoopError.apiError(httpResponse.statusCode, body)
        }
        
        do {
            return try Self.sharedDecoder.decode(T.self, from: data)
        } catch {
            logger.error("Decoding error: \(error)")
            throw WhoopError.decodingError(error.localizedDescription)
        }
    }
    
    private func buildDateQuery(start: Date?, end: Date?, limit: Int) -> [URLQueryItem] {
        var items: [URLQueryItem] = []
        
        if let start {
            items.append(URLQueryItem(name: "start", value: Self.iso8601Formatter.string(from: start)))
        }
        if let end {
            items.append(URLQueryItem(name: "end", value: Self.iso8601Formatter.string(from: end)))
        }
        items.append(URLQueryItem(name: "limit", value: String(limit)))
        
        return items
    }
}

/// Paginated API response
struct PaginatedResponse<T: Decodable>: Decodable {
    let records: [T]
    let nextToken: String?
    
    enum CodingKeys: String, CodingKey {
        case records
        case nextToken = "next_token"
    }
}

/// Health summary for a day
public struct HealthSummary: Codable, Sendable {
    public let date: Date
    public let recovery: Recovery?
    public let sleep: Sleep?
    public let cycle: Cycle?
    
    /// One-liner summary
    public var oneLiner: String {
        var parts: [String] = []
        
        if let r = recovery?.score {
            parts.append("Recovery: \(r.recoveryScore)%")
            parts.append("HRV: \(Int(r.hrvRmssdMilli))ms")
            parts.append("RHR: \(r.restingHeartRate)")
        }
        
        if let s = sleep?.score {
            parts.append("Sleep: \(s.sleepPerformancePercentage)%")
        }
        
        if let c = cycle?.score {
            parts.append("Strain: \(String(format: "%.1f", c.strain))")
        }
        
        return parts.joined(separator: " | ")
    }
}
