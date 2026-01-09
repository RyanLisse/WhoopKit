import Foundation

/// WHOOP Workout/Activity data
public struct Workout: Codable, Sendable, Identifiable {
    public let id: String
    public let userId: Int
    public let createdAt: Date
    public let updatedAt: Date
    public let start: Date
    public let end: Date
    public let timezoneOffset: String
    public let sportId: Int
    public let sportName: String
    public let scoreState: String
    public let score: WorkoutScore
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case start, end
        case timezoneOffset = "timezone_offset"
        case sportId = "sport_id"
        case sportName = "sport_name"
        case scoreState = "score_state"
        case score
    }
    
    /// Duration in minutes
    public var durationMinutes: Int {
        Int(end.timeIntervalSince(start) / 60)
    }
}

public struct WorkoutScore: Codable, Sendable {
    /// Strain score (0-21)
    public let strain: Double
    /// Average heart rate in BPM
    public let averageHeartRate: Int
    /// Max heart rate in BPM
    public let maxHeartRate: Int
    /// Energy burned in kilojoules
    public let kilojoule: Double
    /// Percent of workout with HR data
    public let percentRecorded: Double?
    /// Distance in meters
    public let distanceMeter: Double?
    /// Altitude gain in meters
    public let altitudeGainMeter: Double?
    /// Time in each HR zone
    public let zoneDurations: ZoneDurations?
    
    enum CodingKeys: String, CodingKey {
        case strain
        case averageHeartRate = "average_heart_rate"
        case maxHeartRate = "max_heart_rate"
        case kilojoule
        case percentRecorded = "percent_recorded"
        case distanceMeter = "distance_meter"
        case altitudeGainMeter = "altitude_gain_meter"
        case zoneDurations = "zone_durations"
    }
    
    /// Calories burned (kilojoule to kcal)
    public var calories: Int {
        Int(kilojoule / 4.184)
    }
}

public struct ZoneDurations: Codable, Sendable {
    public let zoneZeroMilli: Int
    public let zoneOneMilli: Int
    public let zoneTwoMilli: Int
    public let zoneThreeMilli: Int
    public let zoneFourMilli: Int
    public let zoneFiveMilli: Int
    
    enum CodingKeys: String, CodingKey {
        case zoneZeroMilli = "zone_zero_milli"
        case zoneOneMilli = "zone_one_milli"
        case zoneTwoMilli = "zone_two_milli"
        case zoneThreeMilli = "zone_three_milli"
        case zoneFourMilli = "zone_four_milli"
        case zoneFiveMilli = "zone_five_milli"
    }
}
