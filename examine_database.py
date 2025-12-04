#!/usr/bin/env python3
"""
Examine the Benchmark Database Excel file structure
"""

import pandas as pd
import sys

def examine_database():
    file_path = '/Users/cocozhang/Desktop/Gap-H-M-benchmark-mapping/Benchmark Database.xlsx'

    # Load Excel file
    excel_file = pd.ExcelFile(file_path)

    print("=" * 80)
    print("BENCHMARK DATABASE STRUCTURE")
    print("=" * 80)

    print(f"\nSheet names: {excel_file.sheet_names}\n")

    # Examine each sheet
    for sheet_name in excel_file.sheet_names:
        print(f"\n{'=' * 80}")
        print(f"SHEET: {sheet_name}")
        print(f"{'=' * 80}\n")

        df = pd.read_excel(file_path, sheet_name=sheet_name)

        print(f"Shape: {df.shape} (rows x columns)")
        print(f"\nColumn names:")
        for i, col in enumerate(df.columns):
            print(f"  {i+1}. {col}")

        print(f"\nFirst 5 rows:")
        print(df.head())

        print(f"\nData types:")
        print(df.dtypes)

        # Check for H&M column
        if 'H&M' in df.columns:
            print(f"\n⚠️ H&M column found!")
            print(f"Current values in H&M column:")
            print(df['H&M'].value_counts(dropna=False))
            print(f"\nTotal rows with empty H&M values: {df['H&M'].isna().sum()}")

if __name__ == "__main__":
    examine_database()
