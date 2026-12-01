"""Secondary Python utility for a simple model-comparison plot.
Run after the R training script: python Python/visualization.py
"""
from pathlib import Path
import pandas as pd
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[1]
source = ROOT / "results" / "model_comparison.csv"
if not source.exists():
    raise FileNotFoundError("Run R/03_train_models.R first to create model_comparison.csv")
results = pd.read_csv(source)
for task, group in results.groupby("task"):
    ax = group.plot(x="model", y="RMSE", kind="bar", legend=False, rot=20,
                    title=f"RMSE comparison: {task}", ylabel="RMSE")
    ax.figure.tight_layout()
    output = ROOT / "results" / "plots" / f"{task}_rmse_comparison.png"
    output.parent.mkdir(parents=True, exist_ok=True)
    ax.figure.savefig(output, dpi=150)
    plt.close(ax.figure)
    print(f"Saved {output.relative_to(ROOT)}")
