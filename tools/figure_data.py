"""Write the data file behind the paper's run-sizing figure from the analysis tables.

Usage: python tools/figure_data.py   (writes figures/data/sizing.csv)
"""
from pathlib import Path

import pandas as pd

PAPER = Path(__file__).resolve().parents[1]
MAIN = PAPER.parent / "mainAnalysis" / "copilot" / "tables"
OUT = PAPER / "figures" / "data"
OUT.mkdir(parents=True, exist_ok=True)

prec = pd.read_csv(MAIN / "m2_6_precision.csv")
prec = prec[prec["mode"].str.startswith("bootstrap")]
prec[["n_per_cell", "core_all", "tau_ge_090", "best_same"]].to_csv(OUT / "sizing.csv", index=False)
print(prec[["n_per_cell", "core_all", "tau_ge_090", "best_same"]].to_string(index=False))
