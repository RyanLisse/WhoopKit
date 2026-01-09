import Foundation
import WhoopCore

@main
struct WhoopTUI {
    static func main() async throws {
        // Load .env file if present
        DotEnv.load()
        print("""
        ╭─────────────────────────────────────────────╮
        │  WHOOP TUI Dashboard                        │
        │  (Coming soon - TauTUI integration)         │
        ╰─────────────────────────────────────────────╯
        """)
        
        // For now, show a simple dashboard
        do {
            let client = try WhoopClient()
            let summary = try await client.getSummary()
            
            print("")
            print("📅 Today's Health Summary")
            print("─────────────────────────")
            
            if let r = summary.recovery?.score {
                let bar = makeBar(r.recoveryScore, max: 100)
                print("Recovery: \(bar) \(r.recoveryScore)% \(r.status.rawValue)")
                print("   HRV: \(Int(r.hrvRmssdMilli))ms | RHR: \(r.restingHeartRate)bpm")
            }
            
            if let s = summary.sleep {
                let perf = s.score.sleepPerformancePercentage
                let bar = makeBar(perf, max: 100)
                let hours = String(format: "%.1f", s.durationHours)
                print("Sleep:    \(bar) \(perf)% (\(hours)h)")
                print("   REM: \(s.score.stageSummary.remMinutes)min | Deep: \(s.score.stageSummary.deepMinutes)min")
            }
            
            if let c = summary.cycle?.score {
                let strainPct = Int(c.strain / 21.0 * 100)
                let bar = makeBar(strainPct, max: 100)
                print("Strain:   \(bar) \(String(format: "%.1f", c.strain))/21")
                print("   Calories: \(c.calories)kcal")
            }
            
            print("")
        } catch {
            print("Error: \(error.localizedDescription)")
            print("\nRun 'whoop auth login' to authenticate.")
        }
    }
    
    static func makeBar(_ value: Int, max: Int, width: Int = 20) -> String {
        let filled = Int(Double(value) / Double(max) * Double(width))
        let empty = width - filled
        return "[\(String(repeating: "█", count: filled))\(String(repeating: "░", count: empty))]"
    }
}
