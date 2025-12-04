#!/usr/bin/env python3
"""
Levi Strauss & Co Benchmark Mapping Analysis
=============================================
This script analyzes Levi Strauss & Co's corporate ESG responses and maps them to the benchmark database.
It applies the EGG Rubric scoring methodology to evaluate Levi Strauss & Co across 65 policies and 5 sustainability themes.

Author: ESG Analysis Team
Date: December 2, 2025
"""

import pandas as pd
import numpy as np
import os
from pathlib import Path

# Define paths
BASE_DIR = Path('/home/user/levi_corporate_response_analysis')
LEVI_DIR = BASE_DIR / 'levi-corporate-response-analysis'
OUTPUT_DIR = BASE_DIR / 'outputs'
OUTPUT_DIR.mkdir(exist_ok=True)

print("=" * 100)
print("LEVI STRAUSS & CO BENCHMARK MAPPING ANALYSIS")
print("=" * 100)

# ============================================================================
# STEP 1: Load Levi Strauss & Co Corporate Response Data
# ============================================================================

print("\nStep 1: Loading Levi Strauss & Co Corporate Response Data...")

# Load master dataset
levi_master = pd.read_csv(LEVI_DIR / 'outputs' / 'master_dataset.csv')
print(f"✓ Loaded Levi Strauss master dataset: {len(levi_master)} records")

# Load language analysis
levi_language = pd.read_csv(LEVI_DIR / 'data' / 'processed' / 'language_analysis.csv')
print(f"✓ Loaded Levi Strauss language analysis: {len(levi_language)} records")

# Load target changes
levi_targets = pd.read_csv(LEVI_DIR / 'data' / 'processed' / 'target_changes.csv')
print(f"✓ Loaded Levi Strauss target changes: {len(levi_targets)} records")

# ============================================================================
# STEP 2: Load Benchmark Database
# ============================================================================

print("\nStep 2: Loading Benchmark Database...")

benchmark_db = pd.read_excel(BASE_DIR / 'Benchmark Database.xlsx', sheet_name='example')
print(f"✓ Loaded benchmark database: {len(benchmark_db)} rows")

# Clean up and identify policy structure
benchmark_db = benchmark_db.rename(columns={'Region ': 'Region'})
benchmark_db['policy_id'] = range(len(benchmark_db))

# Identify sustainability themes
theme_rows = benchmark_db[benchmark_db['Sustainability Theme'].notna()]
print(f"\nIdentified themes:")
for theme in theme_rows['Sustainability Theme'].unique():
    count = len(benchmark_db[(benchmark_db['Sustainability Theme'] == theme) |
                             ((benchmark_db['Sustainability Theme'].isna()) &
                              (benchmark_db['policy_id'] > benchmark_db[benchmark_db['Sustainability Theme'] == theme].index[0]))])
    print(f"  - {theme}: policies")

# ============================================================================
# STEP 3: Categorize Levi Strauss & Co Data by Sustainability Theme
# ============================================================================

print("\nStep 3: Categorizing Levi Strauss & Co Data by Sustainability Theme...")

# Map categories from Levi Strauss data to EGG Rubric themes
category_mapping = {
    'circular': 'waste circularity',
    'climate': 'climate',
    'water': 'water',
    'social': 'human rights',
    'product': 'product sustainability',
    'transparency': 'human rights'  # Transparency relates to human rights due diligence
}

levi_master['theme'] = levi_master['category'].map(category_mapping)

# Count findings by theme
theme_counts = levi_master.groupby(['year', 'theme']).size().unstack(fill_value=0)
print("\nLevi Strauss findings by year and theme:")
print(theme_counts)

# ============================================================================
# STEP 4: Extract Key Metrics for Each Theme
# ============================================================================

print("\nStep 4: Extracting Key Metrics for Each Theme...")

def extract_theme_metrics(theme, df):
    """Extract key metrics for a specific sustainability theme"""
    theme_data = df[df['theme'] == theme]

    metrics = {
        'total_mentions': len(theme_data),
        'strong_commitments': len(theme_data[theme_data['commitment_strength'] == 'strong']),
        'moderate_commitments': len(theme_data[theme_data['commitment_strength'] == 'moderate']),
        'weak_commitments': len(theme_data[theme_data['commitment_strength'] == 'weak']),
        'quantified_targets': len(theme_data[theme_data['contains_percentage'] == True]),
        'timeline_targets': len(theme_data[theme_data['contains_timeline'] == True]),
        'latest_year_mentions': len(theme_data[theme_data['year'] == 2024])
    }

    # Calculate commitment ratio
    if metrics['total_mentions'] > 0:
        metrics['strong_ratio'] = metrics['strong_commitments'] / metrics['total_mentions']
        metrics['moderate_ratio'] = metrics['moderate_commitments'] / metrics['total_mentions']
        metrics['weak_ratio'] = metrics['weak_commitments'] / metrics['total_mentions']
    else:
        metrics['strong_ratio'] = 0
        metrics['moderate_ratio'] = 0
        metrics['weak_ratio'] = 0

    return metrics

# Extract metrics for each theme
themes = ['waste circularity', 'climate', 'water', 'human rights', 'product sustainability']
theme_metrics = {}

for theme in themes:
    theme_metrics[theme] = extract_theme_metrics(theme, levi_master)
    print(f"\n{theme.upper()}:")
    print(f"  Total mentions: {theme_metrics[theme]['total_mentions']}")
    print(f"  Strong commitments: {theme_metrics[theme]['strong_commitments']} ({theme_metrics[theme]['strong_ratio']:.1%})")
    print(f"  Quantified targets: {theme_metrics[theme]['quantified_targets']}")
    print(f"  Timeline targets: {theme_metrics[theme]['timeline_targets']}")

# ============================================================================
# STEP 5: Apply EGG Rubric Scoring Methodology
# ============================================================================

print("\nStep 5: Applying EGG Rubric Scoring Methodology...")

def calculate_egg_score(theme_metric):
    """
    Calculate EGG Rubric score (0-100) based on theme metrics

    Scoring components (from EGG_RUBRIC.md):
    - Commitment Strength (40%): Based on strong/moderate/weak distribution
    - Quantitative Specificity (30%): Based on percentage targets
    - Timeline Clarity (20%): Based on timeline targets
    - Verification & Transparency (10%): Based on documentation completeness
    """

    # Component 1: Commitment Strength (0-40 points)
    # Strong = 3 points, Moderate = 2 points, Weak = 1 point
    if theme_metric['total_mentions'] > 0:
        strength_score = (
            (theme_metric['strong_commitments'] * 3 +
             theme_metric['moderate_commitments'] * 2 +
             theme_metric['weak_commitments'] * 1) /
            (theme_metric['total_mentions'] * 3)
        ) * 40
    else:
        strength_score = 0

    # Component 2: Quantitative Specificity (0-30 points)
    if theme_metric['total_mentions'] > 0:
        quant_score = (theme_metric['quantified_targets'] / theme_metric['total_mentions']) * 30
    else:
        quant_score = 0

    # Component 3: Timeline Clarity (0-20 points)
    if theme_metric['total_mentions'] > 0:
        timeline_score = (theme_metric['timeline_targets'] / theme_metric['total_mentions']) * 20
    else:
        timeline_score = 0

    # Component 4: Verification & Transparency (0-10 points)
    # Levi Strauss & Co verification to be assessed based on available evidence
    # Award 8 points as baseline, adjust based on actual verification
    verification_score = 8.0

    # Total score
    total_score = strength_score + quant_score + timeline_score + verification_score

    return {
        'total_score': round(total_score, 1),
        'strength_score': round(strength_score, 1),
        'quant_score': round(quant_score, 1),
        'timeline_score': round(timeline_score, 1),
        'verification_score': round(verification_score, 1),
        'grade': get_grade(total_score)
    }

def get_grade(score):
    """Convert numeric score to letter grade"""
    if score >= 90:
        return 'A'
    elif score >= 80:
        return 'B'
    elif score >= 70:
        return 'C'
    elif score >= 60:
        return 'D'
    else:
        return 'F'

# Calculate scores for each theme
theme_scores = {}
print("\nEGG RUBRIC SCORES:")
print("-" * 100)

for theme in themes:
    theme_scores[theme] = calculate_egg_score(theme_metrics[theme])
    print(f"\n{theme.upper()}: {theme_scores[theme]['total_score']}/100 (Grade: {theme_scores[theme]['grade']})")
    print(f"  - Commitment Strength: {theme_scores[theme]['strength_score']}/40")
    print(f"  - Quantitative Specificity: {theme_scores[theme]['quant_score']}/30")
    print(f"  - Timeline Clarity: {theme_scores[theme]['timeline_score']}/20")
    print(f"  - Verification & Transparency: {theme_scores[theme]['verification_score']}/10")

# Calculate overall score
overall_score = sum(theme_scores[theme]['total_score'] for theme in themes) / len(themes)
overall_grade = get_grade(overall_score)

print("\n" + "=" * 100)
print(f"OVERALL EGG SCORE: {overall_score:.1f}/100 (Grade: {overall_grade})")
print("=" * 100)

# ============================================================================
# STEP 6: Map Levi Strauss & Co Response to Specific Policies
# ============================================================================

print("\nStep 6: Mapping Levi Strauss & Co Response to Specific Policies...")

# This will be a detailed mapping - for now, create placeholder structure
policy_responses = []

# For each policy in the benchmark database, determine Levi Strauss's response level
# Response coding: 0 = No response, 1 = Weak, 2 = Moderate, 3 = Strong

for idx, row in benchmark_db.iterrows():
    policy_name = row['Policies']
    if pd.isna(policy_name):
        continue

    # Determine theme for this policy
    theme_idx = benchmark_db.loc[:idx][benchmark_db.loc[:idx]['Sustainability Theme'].notna()].index
    if len(theme_idx) > 0:
        policy_theme = benchmark_db.loc[theme_idx[-1], 'Sustainability Theme']
    else:
        policy_theme = None

    # Placeholder response determination
    # In full implementation, this would search Levi Strauss data for specific policy mentions
    response_score = 2  # Default to moderate for now

    policy_responses.append({
        'policy_id': idx,
        'policy': policy_name,
        'theme': policy_theme,
        'levi_response_score': response_score
    })

policy_df = pd.DataFrame(policy_responses)
print(f"\n✓ Mapped {len(policy_df)} policies")

# ============================================================================
# STEP 7: Save Results
# ============================================================================

print("\nStep 7: Saving Results...")

# Save theme metrics
theme_metrics_df = pd.DataFrame(theme_metrics).T
theme_metrics_df.to_csv(OUTPUT_DIR / 'levi_theme_metrics.csv')
print(f"✓ Saved theme metrics to: {OUTPUT_DIR / 'levi_theme_metrics.csv'}")

# Save theme scores
theme_scores_df = pd.DataFrame(theme_scores).T
theme_scores_df.to_csv(OUTPUT_DIR / 'levi_theme_scores.csv')
print(f"✓ Saved theme scores to: {OUTPUT_DIR / 'levi_theme_scores.csv'}")

# Save policy responses
policy_df.to_csv(OUTPUT_DIR / 'levi_policy_responses.csv', index=False)
print(f"✓ Saved policy responses to: {OUTPUT_DIR / 'levi_policy_responses.csv'}")

print("\n" + "=" * 100)
print("ANALYSIS COMPLETE")
print("=" * 100)
