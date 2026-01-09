import Testing
@testable import WhoopCore

@Test func testRecoveryStatus() {
    // Green: 67-100
    #expect(RecoveryScore.testScore(recovery: 75).status == .green)
    #expect(RecoveryScore.testScore(recovery: 100).status == .green)
    
    // Yellow: 34-66
    #expect(RecoveryScore.testScore(recovery: 50).status == .yellow)
    #expect(RecoveryScore.testScore(recovery: 34).status == .yellow)
    
    // Red: 0-33
    #expect(RecoveryScore.testScore(recovery: 33).status == .red)
    #expect(RecoveryScore.testScore(recovery: 0).status == .red)
}

@Test func testSleepDuration() {
    let formatter = ISO8601DateFormatter()
    let start = formatter.date(from: "2026-01-09T23:00:00Z")!
    let end = formatter.date(from: "2026-01-10T07:00:00Z")!
    
    let sleep = Sleep.testSleep(start: start, end: end)
    #expect(sleep.durationHours == 8.0)
}

@Test func testWorkoutCalories() {
    let score = WorkoutScore.testScore(kilojoule: 4184) // 1000 kcal
    #expect(score.calories == 1000)
}

// Test helpers
extension RecoveryScore {
    static func testScore(recovery: Int) -> RecoveryScore {
        RecoveryScore(
            recoveryScore: recovery,
            restingHeartRate: 55,
            hrvRmssdMilli: 45.0,
            spo2Percentage: 96.0,
            skinTempCelsius: 33.5,
            userCalibrating: false
        )
    }
}

extension Sleep {
    static func testSleep(start: Date, end: Date) -> Sleep {
        Sleep(
            id: "test",
            cycleId: 1,
            userId: 1,
            createdAt: Date(),
            updatedAt: Date(),
            start: start,
            end: end,
            timezoneOffset: "+00:00",
            nap: false,
            scoreState: "SCORED",
            score: SleepScore(
                stageSummary: StageSummary(
                    totalInBedTimeMilli: 28800000,
                    totalAwakeTimeMilli: 0,
                    totalLightSleepTimeMilli: 14400000,
                    totalSlowWaveSleepTimeMilli: 7200000,
                    totalRemSleepTimeMilli: 7200000,
                    sleepCycleCount: 4,
                    disturbanceCount: 2
                ),
                sleepNeeded: SleepNeeded(
                    baselineMilli: 27000000,
                    needFromSleepDebtMilli: 0,
                    needFromRecentStrainMilli: 0,
                    needFromRecentNapMilli: nil
                ),
                respiratoryRate: 14.5,
                sleepPerformancePercentage: 85,
                sleepConsistencyPercentage: 90,
                sleepEfficiencyPercentage: 92.5
            )
        )
    }
}

extension WorkoutScore {
    static func testScore(kilojoule: Double) -> WorkoutScore {
        WorkoutScore(
            strain: 10.5,
            averageHeartRate: 135,
            maxHeartRate: 175,
            kilojoule: kilojoule,
            percentRecorded: 100,
            distanceMeter: 5000,
            altitudeGainMeter: nil,
            zoneDurations: nil
        )
    }
}
