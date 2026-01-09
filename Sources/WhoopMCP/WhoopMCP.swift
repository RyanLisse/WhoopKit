import Foundation
import MCP
import Logging
import WhoopCore

@main
struct WhoopMCP {
    static func main() async throws {
        // Load .env file if present
        DotEnv.load()
        // Create server with tool capabilities
        let server = Server(
            name: "whoop-mcp",
            version: "1.0.0",
            instructions: "WHOOP health data server. Get recovery, sleep, strain metrics.",
            capabilities: .init(
                tools: .init(listChanged: false)
            )
        )
        
        // Register tool list handler
        await server.withMethodHandler(ListTools.self) { _ in
            let tools = [
                Tool(
                    name: "whoop_get_summary",
                    description: "Get WHOOP health summary for a date. Returns recovery score, HRV, sleep performance, and strain.",
                    inputSchema: .object([
                        "type": "object",
                        "properties": .object([
                            "date": .object([
                                "type": "string",
                                "description": "Date in YYYY-MM-DD format (optional, defaults to today)"
                            ])
                        ])
                    ])
                ),
                Tool(
                    name: "whoop_get_recovery",
                    description: "Get detailed WHOOP recovery data including HRV, resting heart rate, SpO2, and skin temperature.",
                    inputSchema: .object([
                        "type": "object",
                        "properties": .object([
                            "date": .object([
                                "type": "string",
                                "description": "Date in YYYY-MM-DD format (optional)"
                            ])
                        ])
                    ])
                ),
                Tool(
                    name: "whoop_get_sleep",
                    description: "Get WHOOP sleep data including duration, stages, and performance metrics.",
                    inputSchema: .object([
                        "type": "object",
                        "properties": .object([
                            "date": .object([
                                "type": "string",
                                "description": "Date in YYYY-MM-DD format (optional)"
                            ])
                        ])
                    ])
                ),
                Tool(
                    name: "whoop_auth_status",
                    description: "Check WHOOP authentication status.",
                    inputSchema: .object([
                        "type": "object",
                        "properties": .object([:])
                    ])
                )
            ]
            return ListTools.Result(tools: tools)
        }
        
        // Register tool call handler
        await server.withMethodHandler(CallTool.self) { params in
            do {
                let result = try await handleToolCall(name: params.name, arguments: params.arguments)
                return CallTool.Result(content: [.text(result)], isError: false)
            } catch {
                return CallTool.Result(content: [.text("Error: \(error.localizedDescription)")], isError: true)
            }
        }
        
        // Start server on stdio
        let transport = StdioTransport()
        try await server.start(transport: transport)
        
        // Keep running until cancelled
        while !Task.isCancelled {
            try await Task.sleep(for: .seconds(3600))
        }
    }
    
    static func handleToolCall(name: String, arguments: [String: Value]?) async throws -> String {
        let dateStr = arguments?["date"]?.stringValue
        let date = dateStr.flatMap { DateFormatting.parseDate($0) } ?? Date()

        switch name {
        case "whoop_get_summary":
            let client = try WhoopClient()
            let summary = try await client.getSummary(date: date)

            var result = "📅 \(DateFormatting.formatDate(date))\n"
            
            if let r = summary.recovery?.score {
                result += "🔋 Recovery: \(r.recoveryScore)% | HRV: \(Int(r.hrvRmssdMilli))ms | RHR: \(r.restingHeartRate)bpm\n"
            }
            
            if let sleep = summary.sleep {
                result += "😴 Sleep: \(sleep.score.sleepPerformancePercentage)% | \(String(format: "%.1f", sleep.durationHours))h\n"
            }
            
            if let c = summary.cycle?.score {
                result += "🔥 Strain: \(String(format: "%.1f", c.strain))\n"
            }
            
            return result
            
        case "whoop_get_recovery":
            let client = try WhoopClient()
            let (start, end) = DateFormatting.dayRange(for: date)
            let data = try await client.getRecovery(start: start, end: end, limit: 1)
            
            guard let recovery = data.first else {
                return "No recovery data available for \(DateFormatting.formatDate(date))"
            }
            
            let s = recovery.score
            var result = "🔋 Recovery: \(s.recoveryScore)%\n"
            result += "   HRV: \(Int(s.hrvRmssdMilli))ms\n"
            result += "   RHR: \(s.restingHeartRate)bpm\n"
            if let spo2 = s.spo2Percentage {
                result += "   SpO2: \(String(format: "%.1f", spo2))%\n"
            }
            if let temp = s.skinTempCelsius {
                result += "   Skin temp: \(String(format: "%.1f", temp))°C\n"
            }
            result += "   Status: \(s.status.description)"
            
            return result
            
        case "whoop_get_sleep":
            let client = try WhoopClient()
            let (start, end) = DateFormatting.dayRange(for: date)
            let data = try await client.getSleep(start: start, end: end, limit: 1)
            
            guard let sleep = data.first else {
                return "No sleep data available for \(DateFormatting.formatDate(date))"
            }
            
            let s = sleep.score
            var result = "😴 Sleep Performance: \(s.sleepPerformancePercentage)%\n"
            result += "   Duration: \(String(format: "%.1f", sleep.durationHours))h\n"
            result += "   Efficiency: \(String(format: "%.1f", s.sleepEfficiencyPercentage))%\n"
            result += "   REM: \(s.stageSummary.remMinutes)min\n"
            result += "   Deep: \(s.stageSummary.deepMinutes)min\n"
            result += "   Light: \(s.stageSummary.lightMinutes)min\n"
            result += "   Respiratory rate: \(String(format: "%.1f", s.respiratoryRate))"
            
            return result
            
        case "whoop_auth_status":
            let auth = try OAuthManager()
            let status = try await auth.getStatus()
            let icon = status.authenticated ? "✅" : "❌"
            return "\(icon) \(status.formattedDescription)"
            
        default:
            return "Unknown tool: \(name)"
        }
    }
}
