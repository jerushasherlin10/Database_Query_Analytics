"""Secondary Python utility: validate processed CSV outputs.
Run from the project root: python Python/data_validation.py
R remains responsible for preprocessing, training, and model evaluation.
"""
from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data" / "processed"
FILES = {
    "radius_queries.csv": ["x", "y", "radius"],
    "radius_queries_count.csv": ["x", "y", "radius", "count"],
    "range_queries_aggregates.csv": ["query_id", "x", "y", "x_range", "y_range", "count", "sum", "avg"],
}

for filename, expected_columns in FILES.items():
    path = DATA / filename
    if not path.exists():
        raise FileNotFoundError(f"Missing {path}. Run R/01_data_preprocessing.R first.")
    frame = pd.read_csv(path)
    if list(frame.columns) != expected_columns:
        raise ValueError(f"Unexpected columns in {filename}: {list(frame.columns)}")
    print(f"{filename}: rows={len(frame):,}, columns={len(frame.columns)}, missing={int(frame.isna().sum().sum())}")

print("Python validation passed.")
