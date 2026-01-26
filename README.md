# WhoopKit 💪

```
╦ ╦╦ ╦╔═╗╔═╗╔═╗╦╔═╦╔╦╗
║║║╠═╣║ ║║ ║╠═╝╠╩╗║ ║ 
╚╩╝╩ ╩╚═╝╚═╝╩  ╩ ╩╩ ╩ 
```

![Swift 6](https://img.shields.io/badge/Swift-6.0-orange.svg)
![macOS 14+](https://img.shields.io/badge/macOS-14+-blue.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)

A Swift CLI + MCP server for WHOOP health data. Built following the Quorum/Peekaboo architecture.

## Features

- 🔐 **Secure OAuth** - Tokens stored in macOS Keychain with auto-refresh
- 📊 **Health Data** - Recovery, Sleep, Workouts, Strain
- 💻 **CLI** - Full-featured command-line interface
- 🖥️ **TUI** - Terminal dashboard (coming soon)
- 🔌 **MCP** - Model Context Protocol server for AI agents

## Installation

```bash
# Clone and build
git clone https://github.com/RyanLisse/WhoopKit
cd WhoopKit
swift build -c release

# Install to PATH
cp .build/release/whoop ~/.local/bin/
cp .build/release/whoop-mcp ~/.local/bin/
```

## Setup

### 1. Get WHOOP API Credentials

1. Go to [developer.whoop.com](https://developer.whoop.com)
2. Create an application
3. Note your Client ID, Client Secret, and set Redirect URI to `http://localhost:8000/auth/callback`

### 2. Set Environment Variables

```bash
export WHOOP_CLIENT_ID="your-client-id"
export WHOOP_CLIENT_SECRET="your-client-secret"
export WHOOP_REDIRECT_URI="http://localhost:8000/auth/callback"
```

### 3. Authenticate

```bash
whoop auth login
```

This opens your browser for OAuth. After authorization, tokens are securely stored in Keychain and auto-refresh - **no need to login every hour!**

## CLI Usage

```bash
# Quick summary
whoop summary
# Output: 2026-01-09 | Recovery: 41% | HRV: 44ms | RHR: 54 | Sleep: 41% | Strain: 0.5

# Pretty output
whoop summary --pretty

# Recovery details
whoop recovery --pretty

# Sleep analysis
whoop sleep --pretty

# Recent workouts
whoop workout --limit 5

# Specific date
whoop summary --date 2026-01-08

# JSON output (for scripting)
whoop recovery --json
```

## MCP Server

For AI agents (Claude, etc.):

```bash
whoop-mcp
```

### Available Tools

| Tool | Description |
|------|-------------|
| `whoop_get_summary` | Health summary for a date |
| `whoop_get_recovery` | Recovery score, HRV, RHR |
| `whoop_get_sleep` | Sleep performance and stages |
| `whoop_auth_status` | Check authentication status |

## Architecture

```mermaid
flowchart LR
  subgraph CLI[CLI / TUI]
    WhoopCLI[WhoopCLI]
    WhoopTUI[WhoopTUI]
  end

  subgraph Core[Core Library]
    WhoopCore[WhoopCore]
    Auth[Auth (OAuth + Keychain)]
    API[API Client]
    Models[Models]
  end

  subgraph MCP[MCP Server]
    WhoopMCP[WhoopMCP]
  end

  WhoopCLI --> WhoopCore
  WhoopTUI --> WhoopCore
  WhoopMCP --> WhoopCore

  WhoopCore --> Auth
  WhoopCore --> API
  WhoopCore --> Models

  Auth --> API
  API --> WhoopAPI[(WHOOP API)]
```

```
Sources/
├── WhoopCore/          # Core library
│   ├── Models/         # Recovery, Sleep, Workout, etc.
│   ├── Auth/           # OAuth + Keychain storage
│   └── API/            # WHOOP API client
├── WhoopCLI/           # CLI (ArgumentParser)
├── WhoopTUI/           # TUI dashboard
└── WhoopMCP/           # MCP server
```

## OAuth Flow

```
┌──────────────────────────────────────────────────────────┐
│                     OAuth Flow                           │
├──────────────────────────────────────────────────────────┤
│                                                          │
│  1. First Run                                            │
│     └─> Browser OAuth ──> Get Tokens ──> Save to Keychain│
│                                                          │
│  2. Subsequent Runs                                      │
│     └─> Load from Keychain ──> Auto-refresh if needed    │
│                                                          │
│  3. Token Expiry                                         │
│     └─> access_token: 1 hour (auto-refresh)              │
│     └─> refresh_token: ~30 days (re-login only then)     │
│                                                          │
└──────────────────────────────────────────────────────────┘
```

## Dependencies

- [swift-argument-parser](https://github.com/apple/swift-argument-parser) - CLI
- [swift-sdk](https://github.com/modelcontextprotocol/swift-sdk) - MCP
- [swift-log](https://github.com/apple/swift-log) - Logging

## Data Models

### Recovery
```swift
struct Recovery {
    let score: RecoveryScore  // 0-100%
    // score.recoveryScore, score.hrvRmssdMilli, score.restingHeartRate
}
```

### Sleep
```swift
struct Sleep {
    let durationHours: Double
    let score: SleepScore  // performance, efficiency, stages
}
```

### Workout
```swift
struct Workout {
    let sportName: String
    let score: WorkoutScore  // strain, HR, calories
}
```

## License

MIT

## Author

Ryan Lisse ([@RyanLisse](https://github.com/RyanLisse))
