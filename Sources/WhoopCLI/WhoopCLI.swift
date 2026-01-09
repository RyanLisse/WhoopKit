import ArgumentParser
import Foundation
import WhoopCore

@main
struct WhoopCLI: AsyncParsableCommand {
    
    static func main() async {
        // Load .env file if present
        DotEnv.load()
        
        do {
            var command = try parseAsRoot()
            if var asyncCommand = command as? any AsyncParsableCommand {
                try await asyncCommand.run()
            } else {
                try command.run()
            }
        } catch {
            exit(withError: error)
        }
    }
    
    static let configuration = CommandConfiguration(
        commandName: "whoop",
        abstract: "💪 WHOOP health data CLI",
        version: "1.0.0",
        subcommands: [
            AuthCommand.self,
            SummaryCommand.self,
            RecoveryCommand.self,
            SleepCommand.self,
            WorkoutCommand.self,
        ],
        defaultSubcommand: SummaryCommand.self
    )
}

// MARK: - Auth Command

struct AuthCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "auth",
        abstract: "Manage authentication"
    )
    
    @Argument(help: "Action: login, logout, or status")
    var action: String
    
    mutating func run() async throws {
        let auth = try OAuthManager()
        
        switch action {
        case "login":
            print("Opening browser for authorization...")
            print("Waiting for callback...")
            try await auth.login()
            print("✅ Authentication successful!")
        case "logout":
            try await auth.logout()
            print("✅ Logged out successfully")
        case "status":
            let status = try await auth.getStatus()
            let icon = status.authenticated ? "✅" : "❌"
            print("\(icon) \(status.formattedDescription)")
        default:
            print("Unknown action: \(action)")
            print("Use: login, logout, or status")
        }
    }
}

// MARK: - Summary Command

struct SummaryCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "summary",
        abstract: "Health summary for today"
    )
    
    @Option(name: .shortAndLong, help: "Date (YYYY-MM-DD)")
    var date: String?
    
    @Flag(name: .shortAndLong, help: "Human-readable output")
    var pretty = false
    
    @Flag(name: .long, help: "JSON output")
    var json = false
    
    mutating func run() async throws {
        let client = try WhoopClient()
        let targetDate = parseDate(date) ?? Date()
        let summary = try await client.getSummary(date: targetDate)
        
        if json {
            printJSON(summary)
        } else if pretty {
            printPrettySummary(summary)
        } else {
            let dateStr = formatDate(targetDate)
            print("\(dateStr) | \(summary.oneLiner)")
        }
    }
}

// MARK: - Recovery Command

struct RecoveryCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "recovery",
        abstract: "Recovery data"
    )
    
    @Option(name: .shortAndLong, help: "Date (YYYY-MM-DD)")
    var date: String?
    
    @Flag(name: .shortAndLong, help: "Human-readable output")
    var pretty = false
    
    @Flag(name: .long, help: "JSON output")
    var json = false
    
    mutating func run() async throws {
        let client = try WhoopClient()
        let (start, end) = getDateRange(date)
        let data = try await client.getRecovery(start: start, end: end, limit: 1)
        
        if json {
            printJSON(data)
        } else if let recovery = data.first {
            if pretty {
                printPrettyRecovery(recovery)
            } else {
                let s = recovery.score
                print("Recovery: \(s.recoveryScore)% | HRV: \(Int(s.hrvRmssdMilli))ms | RHR: \(s.restingHeartRate)bpm")
            }
        } else {
            print("No recovery data available")
        }
    }
}

// MARK: - Sleep Command

struct SleepCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "sleep",
        abstract: "Sleep data"
    )
    
    @Option(name: .shortAndLong, help: "Date (YYYY-MM-DD)")
    var date: String?
    
    @Flag(name: .shortAndLong, help: "Human-readable output")
    var pretty = false
    
    @Flag(name: .long, help: "JSON output")
    var json = false
    
    mutating func run() async throws {
        let client = try WhoopClient()
        let (start, end) = getDateRange(date)
        let data = try await client.getSleep(start: start, end: end, limit: 1)
        
        if json {
            printJSON(data)
        } else if let sleep = data.first {
            if pretty {
                printPrettySleep(sleep)
            } else {
                let s = sleep.score
                let hours = String(format: "%.1f", sleep.durationHours)
                print("Sleep: \(s.sleepPerformancePercentage)% | \(hours)h | Efficiency: \(Int(s.sleepEfficiencyPercentage))%")
            }
        } else {
            print("No sleep data available")
        }
    }
}

// MARK: - Workout Command

struct WorkoutCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "workout",
        abstract: "Workout data"
    )
    
    @Option(name: .shortAndLong, help: "Date (YYYY-MM-DD)")
    var date: String?
    
    @Option(name: .shortAndLong, help: "Max results")
    var limit: Int = 5
    
    @Flag(name: .shortAndLong, help: "Human-readable output")
    var pretty = false
    
    @Flag(name: .long, help: "JSON output")
    var json = false
    
    mutating func run() async throws {
        let client = try WhoopClient()
        let (start, end) = getDateRange(date)
        let data = try await client.getWorkouts(start: start, end: end, limit: limit)
        
        if json {
            printJSON(data)
        } else if data.isEmpty {
            print("No workouts found")
        } else {
            for workout in data {
                if pretty {
                    printPrettyWorkout(workout)
                } else {
                    let s = workout.score
                    print("\(workout.sportName) | Strain: \(String(format: "%.1f", s.strain)) | \(workout.durationMinutes)min | \(s.calories)kcal")
                }
            }
        }
    }
}

// MARK: - Helpers

private func parseDate(_ string: String?) -> Date? {
    guard let string else { return nil }
    return DateFormatting.parseDate(string)
}

private func formatDate(_ date: Date) -> String {
    DateFormatting.formatDate(date)
}

private func getDateRange(_ dateString: String?) -> (start: Date?, end: Date?) {
    DateFormatting.getDateRange(dateString)
}

private func printJSON<T: Encodable>(_ value: T) {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    encoder.dateEncodingStrategy = .iso8601
    if let data = try? encoder.encode(value),
       let json = String(data: data, encoding: .utf8) {
        print(json)
    }
}

private func printPrettySummary(_ summary: HealthSummary) {
    print("📅 \(formatDate(summary.date))\n")

    if let r = summary.recovery?.score {
        print("\(r.status.rawValue) Recovery: \(r.recoveryScore)% | HRV: \(Int(r.hrvRmssdMilli))ms | RHR: \(r.restingHeartRate)bpm")
        var extras: [String] = []
        if let spo2 = r.spo2Percentage {
            extras.append("SpO2: \(String(format: "%.1f", spo2))%")
        }
        if let temp = r.skinTempCelsius {
            extras.append("Skin temp: \(String(format: "%.1f", temp))°C")
        }
        if !extras.isEmpty {
            print("   \(extras.joined(separator: " | "))")
        }
    }

    if let s = summary.sleep {
        let score = s.score
        let hours = String(format: "%.1f", s.durationHours)
        print("😴 Sleep: \(score.sleepPerformancePercentage)% | \(hours)h | Efficiency: \(Int(score.sleepEfficiencyPercentage))%")
        print("   REM: \(score.stageSummary.remMinutes)min | Deep: \(score.stageSummary.deepMinutes)min")
    }

    if let c = summary.cycle?.score {
        print("🔥 Strain: \(String(format: "%.1f", c.strain)) | Calories: \(c.calories)kcal")
    }
}

private func printPrettyRecovery(_ recovery: Recovery) {
    let s = recovery.score
    print("\(s.status.rawValue) Recovery: \(s.recoveryScore)%")
    print("   HRV: \(Int(s.hrvRmssdMilli))ms")
    print("   RHR: \(s.restingHeartRate)bpm")
    if let spo2 = s.spo2Percentage {
        print("   SpO2: \(String(format: "%.1f", spo2))%")
    }
    if let temp = s.skinTempCelsius {
        print("   Skin temp: \(String(format: "%.1f", temp))°C")
    }
    print("   Status: \(s.status.description)")
}

private func printPrettySleep(_ sleep: Sleep) {
    let s = sleep.score
    let hours = String(format: "%.1f", sleep.durationHours)
    print("😴 Sleep Performance: \(s.sleepPerformancePercentage)%")
    print("   Duration: \(hours)h")
    print("   Efficiency: \(Int(s.sleepEfficiencyPercentage))%")
    print("   REM: \(s.stageSummary.remMinutes)min")
    print("   Deep: \(s.stageSummary.deepMinutes)min")
    print("   Light: \(s.stageSummary.lightMinutes)min")
    print("   Respiratory rate: \(String(format: "%.1f", s.respiratoryRate))")
}

private func printPrettyWorkout(_ workout: Workout) {
    let s = workout.score
    print("🏋️ \(workout.sportName)")
    print("   Strain: \(String(format: "%.1f", s.strain))")
    print("   Duration: \(workout.durationMinutes)min")
    print("   Avg HR: \(s.averageHeartRate)bpm | Max: \(s.maxHeartRate)bpm")
    print("   Calories: \(s.calories)kcal")
    print("")
}
