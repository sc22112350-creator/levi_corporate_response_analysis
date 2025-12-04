#!/usr/bin/env python3
"""
View the full Benchmark Database to understand the structure
"""

import pandas as pd

def view_database():
    file_path = '/Users/cocozhang/Desktop/Gap-H-M-benchmark-mapping/Benchmark Database.xlsx'

    df = pd.read_excel(file_path, sheet_name='example')

    print("=" * 120)
    print("FULL DATABASE VIEW")
    print("=" * 120)

    # Display all rows
    pd.set_option('display.max_rows', None)
    pd.set_option('display.max_columns', None)
    pd.set_option('display.width', 120)
    pd.set_option('display.max_colwidth', 50)

    print(df[['Region ', 'Sustainability Theme', 'Policies']].to_string())

    print("\n" + "=" * 120)
    print("COMPANY COLUMNS (showing first 10 rows with policy data)")
    print("=" * 120)

    # Find rows with actual policy data
    policy_rows = df[df['Policies'].notna()]
    print(f"\nTotal rows with policies: {len(policy_rows)}")
    print(f"\nSample of policy data:")
    print(policy_rows[['Sustainability Theme', 'Policies']].head(20).to_string())

if __name__ == "__main__":
    view_database()
