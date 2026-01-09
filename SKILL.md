---
name: whoopkit
description: Native Swift WHOOP CLI, TUI, and MCP server for health data (recovery, sleep, strain, HRV).
homepage: https://github.com/ryanlisse/WhoopKit
metadata: {"clawdbot":{"emoji":"💪","requires":{"bins":["swift"],"env":["WHOOP_CLIENT_ID","WHOOP_CLIENT_SECRET","WHOOP_REDIRECT_URI"]},"install":[{"id":"swift","kind":"swift","package":"WhoopKit","bins":["whoop","whoop-tui","whoop-mcp"],"label":"Build WhoopKit (Swift)"}]}}
---

# WhoopKit

Native Swift SDK for WHOOP health data with CLI, TUI, and MCP server.

Build: `swift build` | Requires: macOS 14+, Swift 6.0

## Quick Start

```bash
# Set credentials in .env (auto-loaded)
WHOOP_CLIENT_ID=your-client-id
WHOOP_CLIENT_SECRET=your-client-secret
WHOOP_REDIRECT_URI=http://localhost:8000/auth/callback

# Authenticate (one-time, tokens stored in Keychain)
whoop auth login

# Get today's health summary
whoop summary
```

## CLI Commands

| Command | Description |
|---------|-------------|
| `whoop summary` | One-liner: Recovery, HRV, Sleep, Strain |
| `whoop summary --pretty` | Human-readable with emojis |
| `whoop summary --json` | JSON output |
| `whoop recovery` | Recovery score, HRV, RHR, SpO2 |
| `whoop sleep` | Sleep performance, stages, efficiency |
| `whoop workout` | Workouts with strain, HR zones |
| `whoop auth login` | OAuth browser flow |
| `whoop auth status` | Check authentication |
| `whoop auth logout` | Clear tokens |

### Date Selection

```bash
whoop summary --date 2026-01-05
whoop recovery -d 2026-01-05
whoop sleep --date 2026-01-05
whoop workout -d 2026-01-05 --limit 10
```

### Output Formats

```bash
whoop summary              # Compact one-liner
whoop summary --pretty     # Human-readable with emojis
whoop summary --json       # Full JSON output
```

## MCP Server

WhoopKit includes an MCP server for AI agent integration:

```bash
whoop-mcp  # Starts MCP server on stdio
```

### Available Tools

| Tool | Description |
|------|-------------|
| `whoop_get_summary` | Health summary for a date |
| `whoop_get_recovery` | Detailed recovery data |
| `whoop_get_sleep` | Sleep stages and metrics |
| `whoop_auth_status` | Authentication status |

### Claude Desktop Configuration

```json
{
  "mcpServers": {
    "whoop": {
      "command": "/path/to/whoop-mcp",
      "env": {
        "WHOOP_CLIENT_ID": "your-client-id",
        "WHOOP_CLIENT_SECRET": "your-client-secret",
        "WHOOP_REDIRECT_URI": "http://localhost:8000/auth/callback"
      }
    }
  }
}
```

## TUI Dashboard

```bash
whoop-tui  # Terminal dashboard (coming soon)
```

## Data Types

| Type | Fields |
|------|--------|
| **Recovery** | recovery %, HRV (ms), RHR (bpm), SpO2 %, skin temp |
| **Sleep** | performance %, efficiency %, REM/Deep/Light mins, respiratory rate |
| **Workout** | strain (0-21), avg/max HR, calories, HR zones |
| **Cycle** | daily strain, total calories |
| **Profile** | name, email, user ID |
| **Body** | height, weight, max HR |

## Authentication

- **One-time**: Run `whoop auth login`, browser opens, done
- **Storage**: macOS Keychain (secure, persistent)
- **Auto-refresh**: Tokens refreshed automatically before expiry
- **Env loading**: `.env` file auto-loaded from current directory

## Sample Output

```bash
$ whoop summary
2026-01-09 | Recovery: 41% | HRV: 44ms | RHR: 54 | Sleep: 41% | Strain: 4.2

$ whoop summary --pretty
📅 2026-01-09

🟡 Recovery: 41% | HRV: 44ms | RHR: 54bpm
😴 Sleep: 41% | 4.4h | Efficiency: 78%
   REM: 45min | Deep: 52min
🔥 Strain: 4.2 | Calories: 1847kcal

$ whoop recovery --json
[
  {
    "cycle_id": 1244544667,
    "score": {
      "recovery_score": 41,
      "hrv_rmssd_milli": 44.1,
      "resting_heart_rate": 54,
      "spo2_percentage": 96.2,
      "skin_temp_celsius": 35.4
    },
    "score_state": "SCORED"
  }
]
```

## Library Usage (Swift)

```swift
import WhoopCore

let client = try WhoopClient()

// Get today's summary
let summary = try await client.getSummary()
print(summary.oneLiner)

// Get specific data
let recovery = try await client.getRecovery(start: startDate, end: endDate)
let sleep = try await client.getSleep(limit: 7)
let workouts = try await client.getWorkouts(start: lastWeek)
```

## Notes

- macOS Keychain stores tokens securely (survives restarts)
- `.env` files auto-loaded (no need to export)
- WHOOP API v2 (developer.whoop.com)
- Date boundary: 4am local time (WHOOP day cycle)
- Apps with <10 users don't need WHOOP review
