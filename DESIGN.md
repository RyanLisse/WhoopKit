# WhoopKit - Swift WHOOP Health Data Client

## Architecture (Quorum-style)

```
WhoopKit/
├── Package.swift
├── Sources/
│   ├── WhoopCore/           # Core library (no CLI deps)
│   │   ├── Models/          # Codable data models
│   │   ├── Auth/            # OAuth + Keychain
│   │   ├── API/             # HTTP client
│   │   └── Exports.swift
│   ├── WhoopCLI/            # ArgumentParser CLI
│   ├── WhoopTUI/            # TauTUI dashboard
│   └── WhoopMCP/            # MCP server
└── Tests/
```

## OAuth Strategy (No Half-Hour Re-login!)

### Token Lifecycle
- `access_token`: 1 hour validity
- `refresh_token`: ~30 days validity
- Auto-refresh 5 minutes before expiry

### Storage: macOS Keychain
```swift
// Secure storage that persists across app updates
KeychainItem(service: "com.ryanlisse.whoopkit", account: "oauth-tokens")
```

### Flow
1. First run: OAuth browser flow → get tokens → store in Keychain
2. Subsequent runs: Load from Keychain → auto-refresh if needed
3. Only re-auth when refresh_token expires (every ~30 days)

## Data Models

### Recovery
```swift
struct Recovery: Codable, Sendable {
    let cycleId: Int
    let userId: Int
    let score: RecoveryScore
    
    struct RecoveryScore: Codable, Sendable {
        let recoveryScore: Int          // 0-100%
        let restingHeartRate: Int       // BPM
        let hrvRmssdMilli: Double       // HRV in ms
        let spo2Percentage: Double?     // Blood oxygen
        let skinTempCelsius: Double?    // Skin temperature
    }
}
```

### Sleep
```swift
struct Sleep: Codable, Sendable {
    let id: String
    let start: Date
    let end: Date
    let nap: Bool
    let score: SleepScore
    
    struct SleepScore: Codable, Sendable {
        let sleepPerformancePercentage: Int
        let sleepEfficiencyPercentage: Double
        let respiratoryRate: Double
        let stageSummary: StageSummary
    }
}
```

### Workout
```swift
struct Workout: Codable, Sendable {
    let id: String
    let sportName: String
    let start: Date
    let end: Date
    let score: WorkoutScore
    
    struct WorkoutScore: Codable, Sendable {
        let strain: Double              // 0-21
        let averageHeartRate: Int
        let maxHeartRate: Int
        let kilojoule: Double
    }
}
```

## CLI Commands

```bash
# Auth
whoop auth login      # OAuth flow
whoop auth status     # Token status
whoop auth logout     # Clear tokens

# Data
whoop summary         # One-liner: Recovery 41% | HRV 44ms | Sleep 41%
whoop recovery        # Detailed recovery
whoop sleep           # Sleep analysis
whoop workout         # Recent workouts
whoop dash            # TUI dashboard

# Options
--date 2026-01-09     # Specific date
--pretty              # Human-readable
--json                # JSON output
```

## MCP Tools

```typescript
// Tools exposed via MCP
whoop_get_recovery    // Get recovery data
whoop_get_sleep       // Get sleep data
whoop_get_workout     // Get workout data
whoop_get_summary     // Quick health summary
whoop_auth_status     // Check auth status
```

## TUI Dashboard

```
╭─────────────────────────────────────────────╮
│  WHOOP Dashboard - 2026-01-09               │
├─────────────────────────────────────────────┤
│                                             │
│  Recovery: ████████░░ 41%  (Yellow)         │
│  HRV:      44.1 ms   ↓ from 52ms avg        │
│  RHR:      54 bpm    ↑ from 51 avg          │
│                                             │
│  Sleep:    4.4h / 7.5h needed (41%)         │
│  ├─ REM:   55 min                           │
│  ├─ Deep:  92 min                           │
│  └─ Light: 118 min                          │
│                                             │
│  Strain:   0.5 / 21                         │
│  Calories: 1,234 kcal                       │
│                                             │
╰─────────────────────────────────────────────╯
```

## Dependencies

```swift
dependencies: [
    // CLI
    .package(url: "https://github.com/apple/swift-argument-parser", from: "1.5.0"),
    // MCP
    .package(url: "https://github.com/modelcontextprotocol/swift-sdk", from: "0.10.0"),
    // TUI
    .package(url: "https://github.com/steipete/TauTUI", branch: "main"),
    // Logging
    .package(url: "https://github.com/apple/swift-log", from: "1.6.0"),
    // Service lifecycle (MCP)
    .package(url: "https://github.com/swift-server/swift-service-lifecycle", from: "2.6.0"),
]
```

## Build Targets

| Product | Type | Description |
|---------|------|-------------|
| `WhoopCore` | Library | Core models, API, auth |
| `whoop` | Executable | CLI tool |
| `whoop-tui` | Executable | TUI dashboard |
| `whoop-mcp` | Executable | MCP server |

## OAuth Implementation Details

### Keychain Storage
```swift
actor KeychainTokenStore {
    private let service = "com.ryanlisse.whoopkit"
    
    func save(_ tokens: OAuthTokens) throws
    func load() throws -> OAuthTokens?
    func clear() throws
}
```

### Auto-Refresh
```swift
actor OAuthManager {
    private let tokenStore: KeychainTokenStore
    private let httpClient: HTTPClient
    
    func getValidAccessToken() async throws -> String {
        guard let tokens = try tokenStore.load() else {
            throw WhoopError.notAuthenticated
        }
        
        if tokens.isExpiringSoon {
            let newTokens = try await refreshTokens(tokens)
            try tokenStore.save(newTokens)
            return newTokens.accessToken
        }
        
        return tokens.accessToken
    }
}
```

### Browser OAuth Flow
```swift
func startOAuthFlow() async throws {
    // 1. Start local callback server
    let server = CallbackServer(port: 8000)
    
    // 2. Open browser with auth URL
    let authURL = buildAuthURL(state: generateState())
    NSWorkspace.shared.open(authURL)
    
    // 3. Wait for callback
    let code = try await server.waitForCallback()
    
    // 4. Exchange code for tokens
    let tokens = try await exchangeCodeForTokens(code)
    
    // 5. Save to Keychain
    try tokenStore.save(tokens)
}
```

## Environment Variables

```bash
# Required for OAuth
WHOOP_CLIENT_ID=xxx
WHOOP_CLIENT_SECRET=xxx
WHOOP_REDIRECT_URI=http://localhost:8000/auth/callback
```

Or store in Keychain alongside tokens for portability.
