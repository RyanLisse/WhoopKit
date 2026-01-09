import Foundation

/// WHOOP Recovery data
public struct Recovery: Codable, Sendable, Identifiable {
    public let cycleId: Int
    public let sleepId: String
    public let userId: Int
    public let createdAt: Date
    public let updatedAt: Date
    public let scoreState: String
    public let score: RecoveryScore
    
    public var id: Int { cycleId }
    
    enum CodingKeys: String, CodingKey {
        case cycleId = "cycle_id"
        case sleepId = "sleep_id"
        case userId = "user_id"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case scoreState = "score_state"
        case score
    }
}

public struct RecoveryScore: Codable, Sendable {
    /// Recovery percentage (0-100)
    public let recoveryScore: Int
    /// Resting heart rate in BPM
    public let restingHeartRate: Int
    /// Heart rate variability in milliseconds
    public let hrvRmssdMilli: Double
    /// Blood oxygen percentage (optional)
    public let spo2Percentage: Double?
    /// Skin temperature in Celsius (optional)
    public let skinTempCelsius: Double?
    /// Whether user is still calibrating
    public let userCalibrating: Bool?
    
    enum CodingKeys: String, CodingKey {
        case recoveryScore = "recovery_score"
        case restingHeartRate = "resting_heart_rate"
        case hrvRmssdMilli = "hrv_rmssd_milli"
        case spo2Percentage = "spo2_percentage"
        case skinTempCelsius = "skin_temp_celsius"
        case userCalibrating = "user_calibrating"
    }
    
    /// Recovery status based on score
    public var status: RecoveryStatus {
        switch recoveryScore {
        case 0..<34: return .red
        case 34..<67: return .yellow
        default: return .green
        }
    }
}

public enum RecoveryStatus: String, Sendable {
    case red = "🔴"
    case yellow = "🟡"
    case green = "🟢"
    
    public var description: String {
        switch self {
        case .red: return "Take it easy"
        case .yellow: return "Moderate activity"
        case .green: return "Ready to perform"
        }
    }
}
