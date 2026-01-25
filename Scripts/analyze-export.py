#!/usr/bin/env python3
"""
Analyze WHOOP data export and prepare for LanceDB import.

Usage:
    python3 Scripts/analyze-export.py data/exports
"""

import csv
import sys
from pathlib import Path
from datetime import datetime
from collections import defaultdict


def load_csv(filepath):
    """Load CSV file and return headers + rows."""
    with open(filepath, 'r') as f:
        reader = csv.DictReader(f)
        return reader.fieldnames, list(reader)


def analyze_cycles(data_dir):
    """Analyze physiological_cycles.csv."""
    filepath = Path(data_dir) / "physiological_cycles.csv"
    headers, rows = load_csv(filepath)
    
    print(f"\n{'='*60}")
    print(f"PHYSIOLOGICAL CYCLES ANALYSIS")
    print(f"{'='*60}")
    print(f"Total cycles: {len(rows)}")
    
    # Extract dates
    dates = []
    recovery_scores = []
    hrv_values = []
    strain_values = []
    
    for row in rows:
        if row.get('Cycle start time'):
            try:
                dt = datetime.strptime(row['Cycle start time'], '%Y-%m-%d %H:%M:%S')
                dates.append(dt)
            except ValueError:
                pass
        
        if row.get('Recovery score %'):
            try:
                recovery_scores.append(float(row['Recovery score %']))
            except ValueError:
                pass
        
        if row.get('Heart rate variability (ms)'):
            try:
                hrv_values.append(float(row['Heart rate variability (ms)']))
            except ValueError:
                pass
        
        if row.get('Day Strain'):
            try:
                strain_values.append(float(row['Day Strain']))
            except ValueError:
                pass
    
    if dates:
        print(f"Date range: {min(dates).date()} to {max(dates).date()}")
        print(f"Days covered: {len(dates)}")
    
    if recovery_scores:
        print(f"\nRecovery Score:")
        print(f"  Average: {sum(recovery_scores)/len(recovery_scores):.1f}%")
        print(f"  Min: {min(recovery_scores):.0f}%")
        print(f"  Max: {max(recovery_scores):.0f}%")
    
    if hrv_values:
        print(f"\nHRV (ms):")
        print(f"  Average: {sum(hrv_values)/len(hrv_values):.1f}")
        print(f"  Min: {min(hrv_values):.1f}")
        print(f"  Max: {max(hrv_values):.1f}")
    
    if strain_values:
        print(f"\nDay Strain:")
        print(f"  Average: {sum(strain_values)/len(strain_values):.1f}")
        print(f"  Min: {min(strain_values):.1f}")
        print(f"  Max: {max(strain_values):.1f}")


def analyze_workouts(data_dir):
    """Analyze workouts.csv."""
    filepath = Path(data_dir) / "workouts.csv"
    headers, rows = load_csv(filepath)
    
    print(f"\n{'='*60}")
    print(f"WORKOUTS ANALYSIS")
    print(f"{'='*60}")
    print(f"Total workouts: {len(rows)}")
    
    # Activity type distribution
    activities = defaultdict(int)
    strain_values = []
    durations = []
    
    for row in rows:
        activity = row.get('Activity name', 'Unknown')
        activities[activity] += 1
        
        if row.get('Activity Strain'):
            try:
                strain_values.append(float(row['Activity Strain']))
            except ValueError:
                pass
        
        if row.get('Duration (min)'):
            try:
                durations.append(float(row['Duration (min)']))
            except ValueError:
                pass
    
    print(f"\nActivity Types:")
    for activity, count in sorted(activities.items(), key=lambda x: x[1], reverse=True):
        print(f"  {activity}: {count}")
    
    if strain_values:
        print(f"\nWorkout Strain:")
        print(f"  Average: {sum(strain_values)/len(strain_values):.1f}")
        print(f"  Min: {min(strain_values):.1f}")
        print(f"  Max: {max(strain_values):.1f}")
    
    if durations:
        print(f"\nDuration (min):")
        print(f"  Average: {sum(durations)/len(durations):.1f}")
        print(f"  Total: {sum(durations):.0f}")


def analyze_sleeps(data_dir):
    """Analyze sleeps.csv."""
    filepath = Path(data_dir) / "sleeps.csv"
    headers, rows = load_csv(filepath)
    
    print(f"\n{'='*60}")
    print(f"SLEEP ANALYSIS")
    print(f"{'='*60}")
    print(f"Total sleep records: {len(rows)}")
    
    # Count naps vs nights
    naps = sum(1 for row in rows if row.get('Nap', '').lower() == 'true')
    nights = len(rows) - naps
    
    print(f"  Night sleep: {nights}")
    print(f"  Naps: {naps}")
    
    # Sleep performance
    sleep_scores = []
    durations = []
    
    for row in rows:
        if row.get('Sleep performance %'):
            try:
                sleep_scores.append(float(row['Sleep performance %']))
            except ValueError:
                pass
        
        if row.get('Asleep duration (min)'):
            try:
                durations.append(float(row['Asleep duration (min)']) / 60)  # Convert to hours
            except ValueError:
                pass
    
    if sleep_scores:
        print(f"\nSleep Performance %:")
        print(f"  Average: {sum(sleep_scores)/len(sleep_scores):.1f}%")
        print(f"  Min: {min(sleep_scores):.0f}%")
        print(f"  Max: {max(sleep_scores):.0f}%")
    
    if durations:
        print(f"\nSleep Duration (hours):")
        print(f"  Average: {sum(durations)/len(durations):.2f}h")
        print(f"  Min: {min(durations):.1f}h")
        print(f"  Max: {max(durations):.1f}h")


def analyze_journal(data_dir):
    """Analyze journal_entries.csv."""
    filepath = Path(data_dir) / "journal_entries.csv"
    headers, rows = load_csv(filepath)
    
    print(f"\n{'='*60}")
    print(f"JOURNAL ANALYSIS")
    print(f"{'='*60}")
    print(f"Total entries: {len(rows)}")
    
    # Extract unique questions
    questions = set()
    yes_count = 0
    no_count = 0
    
    for row in rows:
        question = row.get('Question text', '')
        if question:
            questions.add(question)
        
        answered_yes = row.get('Answered yes', '').lower()
        if answered_yes == 'true':
            yes_count += 1
        elif answered_yes == 'false':
            no_count += 1
    
    print(f"\nUnique questions: {len(questions)}")
    print(f"Questions with 'Yes': {yes_count}")
    print(f"Questions with 'No': {no_count}")
    
    print(f"\nQuestions tracked:")
    for q in sorted(questions):
        print(f"  - {q}")


def main():
    if len(sys.argv) < 2:
        print("Usage: python3 analyze-export.py <data-dir>")
        sys.exit(1)
    
    data_dir = Path(sys.argv[1])
    
    if not data_dir.exists():
        print(f"Error: Directory not found: {data_dir}")
        sys.exit(1)
    
    print(f"\nAnalyzing WHOOP data export from: {data_dir}")
    print(f"Timestamp: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    
    analyze_cycles(data_dir)
    analyze_workouts(data_dir)
    analyze_sleeps(data_dir)
    analyze_journal(data_dir)
    
    print(f"\n{'='*60}")
    print("Analysis complete!")
    print(f"{'='*60}\n")


if __name__ == "__main__":
    main()
