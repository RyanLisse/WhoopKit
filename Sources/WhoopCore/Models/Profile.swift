import Foundation

/// WHOOP User Profile
public struct Profile: Codable, Sendable {
    public let userId: Int
    public let email: String
    public let firstName: String
    public let lastName: String
    
    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case email
        case firstName = "first_name"
        case lastName = "last_name"
    }
    
    public var fullName: String {
        "\(firstName) \(lastName)"
    }
}

/// WHOOP Body Measurements
public struct Body: Codable, Sendable {
    public let heightMeter: Double
    public let weightKilogram: Double
    public let maxHeartRate: Int
    
    enum CodingKeys: String, CodingKey {
        case heightMeter = "height_meter"
        case weightKilogram = "weight_kilogram"
        case maxHeartRate = "max_heart_rate"
    }
    
    /// Height in cm
    public var heightCm: Int { Int(heightMeter * 100) }
    /// Weight in kg rounded
    public var weightKg: Int { Int(weightKilogram.rounded()) }
}

/// WHOOP Physiological Cycle
public struct Cycle: Codable, Sendable, Identifiable {
    public let id: Int
    public let userId: Int
    public let createdAt: Date
    public let updatedAt: Date
    public let start: Date
    public let end: Date?
    public let timezoneOffset: String
    public let scoreState: String
    public let score: CycleScore
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case start, end
        case timezoneOffset = "timezone_offset"
        case scoreState = "score_state"
        case score
    }
}

public struct CycleScore: Codable, Sendable {
    /// Daily strain (0-21)
    public let strain: Double
    /// Total kilojoules burned
    public let kilojoule: Double
    /// Average heart rate
    public let averageHeartRate: Int
    /// Max heart rate
    public let maxHeartRate: Int
    
    enum CodingKeys: String, CodingKey {
        case strain
        case kilojoule
        case averageHeartRate = "average_heart_rate"
        case maxHeartRate = "max_heart_rate"
    }
    
    /// Calories burned
    public var calories: Int { Int(kilojoule / 4.184) }
}
