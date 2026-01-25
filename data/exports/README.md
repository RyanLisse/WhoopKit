# WHOOP Data Export

**Export Date:** 2026-01-24  
**User ID:** 23888039  
**Source:** WHOOP Data Export

## Files

| File | Rows | Size | Description |
|------|------|------|-------------|
| `physiological_cycles.csv` | 332 | 54 KB | Daily recovery, HRV, strain, sleep metrics |
| `sleeps.csv` | 402 | 55 KB | Detailed sleep sessions (including naps) |
| `workouts.csv` | 201 | 28 KB | Individual workout sessions |
| `journal_entries.csv` | 2,867 | 236 KB | Daily journal tags and answers |

## Data Coverage

Based on `physiological_cycles.csv`, this export contains approximately **332 days** of WHOOP data.

### Date Range
- **Start:** ~August 2024 (estimated from 332 days backward from 2026-01-24)
- **End:** 2026-01-24
- **Export Date:** 2026-01-24

## Schema Reference

### physiological_cycles.csv

| Column | Description |
|--------|-------------|
| `Cycle start time` | Start of the WHOOP cycle |
| `Cycle end time` | End of the WHOOP cycle |
| `Cycle timezone` | Timezone (e.g., UTC+01:00) |
| `Recovery score %` | Recovery percentage (0-100) |
| `Resting heart rate (bpm)` | RHR in beats per minute |
| `Heart rate variability (ms)` | HRV in milliseconds |
| `Skin temp (celsius)` | Skin temperature |
| `Blood oxygen %` | SpO2 percentage |
| `Day Strain` | Daily strain score |
| `Energy burned (cal)` | Total calories burned |
| `Max HR (bpm)` | Maximum heart rate |
| `Average HR (bpm)` | Average heart rate |
| `Sleep performance %` | Sleep score |
| `Sleep need (min)` | Required sleep minutes |
| `Sleep debt (min)` | Sleep debt in minutes |
| `Sleep efficiency %` | Sleep efficiency |

### sleeps.csv

| Column | Description |
|--------|-------------|
| `Cycle start time` | Associated cycle |
| `Sleep onset` | Sleep start time |
| `Wake onset` | Wake time |
| `Sleep performance %` | Sleep score |
| `Respiratory rate (rpm)` | Breaths per minute |
| `Asleep duration (min)` | Total sleep duration |
| `In bed duration (min)` | Total time in bed |
| `Light sleep duration (min)` | Light sleep |
| `Deep (SWS) duration (min)` | Slow-wave sleep |
| `REM duration (min)` | REM sleep |
| `Awake duration (min)` | Time awake during night |
| `Sleep need (min)` | Required sleep |
| `Sleep debt (min)` | Sleep debt |
| `Sleep efficiency %` | Sleep efficiency |
| `Nap` | Boolean - is this a nap? |

### workouts.csv

| Column | Description |
|--------|-------------|
| `Workout start time` | Workout start |
| `Workout end time` | Workout end |
| `Duration (min)` | Total duration |
| `Activity name` | Workout type (e.g., "Elliptical", "Commuting") |
| `Activity Strain` | Workout strain score |
| `Energy burned (cal)` | Calories burned |
| `Max HR (bpm)` | Max heart rate |
| `Average HR (bpm)` | Average heart rate |
| `HR Zone 1-5 %` | Time in each heart rate zone |
| `GPS enabled` | Was GPS tracking on? |

### journal_entries.csv

| Column | Description |
|--------|-------------|
| `Cycle start time` | Associated cycle |
| `Question text` | Journal question (e.g., "Consumed dairy?") |
| `Answered yes` | Boolean response |
| `Notes` | Free-text notes |

## Usage

This export will be imported into LanceDB as part of **Phase 1** of the WhoopKit roadmap:

```bash
# Import CSV data (when Phase 1 is complete)
whoop import --data-dir ./data/exports

# Verify import
whoop stats --days 30

# Query the data
whoop query "Show recovery trends for the last 30 days"
```

## Import Priority

According to PLAN.md Phase 1:

1. ✅ **physiological_cycles.csv** → `daily_stats` + `recovery` tables
2. ✅ **sleeps.csv** → `sleep` table
3. ✅ **workouts.csv** → `workout` table
4. ✅ **journal_entries.csv** → Future analysis (correlations with tags)

## Next Steps

1. **Build LanceDB integration** (Phase 1, Week 1)
2. **Create CSV importer** → LanceDB schema transform
3. **Run bulk import** of all 332 days
4. **Set up daily sync** (Phase 2, Week 1-2)
5. **Generate embeddings** (Phase 4, Week 2-3)

---

**Generated:** 2026-01-25  
**WhoopKit Version:** Planning Phase (Phase 0)
