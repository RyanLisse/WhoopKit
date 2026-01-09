import Foundation

/// WHOOP Sleep data
public struct Sleep: Codable, Sendable, Identifiable {
    public let id: String
    public let cycleId: Int
    public let userId: Int
    public let createdAt: Date
    public let updatedAt: Date
    public let start: Date
    public let end: Date
    public let timezoneOffset: String
    public let nap: Bool
    public let scoreState: String
    public let score: SleepScore
    
    enum CodingKeys: String, CodingKey {
        case id
        case cycleId = "cycle_id"
        case userId = "user_id"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case start, end
        case timezoneOffset = "timezone_offset"
        case nap
        case scoreState = "score_state"
        case score
    }
    
    /// Duration in hours
    public var durationHours: Double {
        end.timeIntervalSince(start) / 3600
    }
}

public struct SleepScore: Codable, Sendable {
    public let stageSummary: StageSummary
    public let sleepNeeded: SleepNeeded
    public let respiratoryRate: Double
    public let sleepPerformancePercentage: Int
    public let sleepConsistencyPercentage: Int
    public let sleepEfficiencyPercentage: Double
    
    enum CodingKeys: String, CodingKey {
        case stageSummary = "stage_summary"
        case sleepNeeded = "sleep_needed"
        case respiratoryRate = "respiratory_rate"
        case sleepPerformancePercentage = "sleep_performance_percentage"
        case sleepConsistencyPercentage = "sleep_consistency_percentage"
        case sleepEfficiencyPercentage = "sleep_efficiency_percentage"
    }
}

public struct StageSummary: Codable, Sendable {
    public let totalInBedTimeMilli: Int
    public let totalAwakeTimeMilli: Int
    public let totalLightSleepTimeMilli: Int
    public let totalSlowWaveSleepTimeMilli: Int
    public let totalRemSleepTimeMilli: Int
    public let sleepCycleCount: Int
    public let disturbanceCount: Int
    
    enum CodingKeys: String, CodingKey {
        case totalInBedTimeMilli = "total_in_bed_time_milli"
        case totalAwakeTimeMilli = "total_awake_time_milli"
        case totalLightSleepTimeMilli = "total_light_sleep_time_milli"
        case totalSlowWaveSleepTimeMilli = "total_slow_wave_sleep_time_milli"
        case totalRemSleepTimeMilli = "total_rem_sleep_time_milli"
        case sleepCycleCount = "sleep_cycle_count"
        case disturbanceCount = "disturbance_count"
    }
    
    /// REM sleep in minutes
    public var remMinutes: Int { totalRemSleepTimeMilli / 60000 }
    /// Deep sleep in minutes
    public var deepMinutes: Int { totalSlowWaveSleepTimeMilli / 60000 }
    /// Light sleep in minutes
    public var lightMinutes: Int { totalLightSleepTimeMilli / 60000 }
    /// Awake time in minutes
    public var awakeMinutes: Int { totalAwakeTimeMilli / 60000 }
}

public struct SleepNeeded: Codable, Sendable {
    public let baselineMilli: Int
    public let needFromSleepDebtMilli: Int
    public let needFromRecentStrainMilli: Int
    public let needFromRecentNapMilli: Int?
    
    enum CodingKeys: String, CodingKey {
        case baselineMilli = "baseline_milli"
        case needFromSleepDebtMilli = "need_from_sleep_debt_milli"
        case needFromRecentStrainMilli = "need_from_recent_strain_milli"
        case needFromRecentNapMilli = "need_from_recent_nap_milli"
    }
    
    /// Total sleep needed in hours
    public var totalHoursNeeded: Double {
        Double(baselineMilli + needFromSleepDebtMilli + needFromRecentStrainMilli) / 3600000
    }
}
