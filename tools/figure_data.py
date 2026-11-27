"""Write the data files behind the paper's pgfplots figures from the analysis tables.

Usage: python tools/figure_data.py   (writes figures/data/*.csv)
"""
import math
from pathlib import Path

import pandas as pd

PAPER = Path(__file__).resolve().parents[1]
EASE = PAPER.parent
GROUND = EASE / "groundingOptionDSubExperiment" / "analysis" / "copilot" / "tables"
MAIN = EASE / "mainAnalysis" / "copilot" / "tables"
OUT = PAPER / "figures" / "data"
OUT.mkdir(parents=True, exist_ok=True)


def wilson(k: int, n: int, z: float = 1.959964) -> tuple[float, float]:
    p = k / n
    centre = (p + z * z / (2 * n)) / (1 + z * z / n)
    half = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / (1 + z * z / n)
    return max(0.0, centre - half), min(1.0, centre + half)


# RQ4 items: execution, hygiene, then the neighbouring-only item, top to bottom.
ORDER = ["Q1", "Q3", "Q5", "Q6", "Q8", "Q2", "Q4", "Q9", "Q10", "Q13", "Q12"]
items = pd.read_csv(GROUND / "p3_11_item_lesson_map.csv").set_index("item").loc[ORDER]
rows = []
for y, (item, r) in enumerate(items.iterrows()):
    lo, hi = wilson(int(r.hybrid_yes), int(r.papers))
    p = r.hybrid_yes / r.papers
    rows.append({"item": item, "group": r.group.replace(" ", "_"), "y": len(ORDER) - 1 - y - (y >= 5) * 0.5 - (y >= 10) * 0.5,
                 "yes": int(r.hybrid_yes), "papers": int(r.papers), "pct": round(100 * p, 2),
                 "err_minus": round(100 * (p - lo), 2), "err_plus": round(100 * (hi - p), 2)})
item_df = pd.DataFrame(rows)
for group, part in item_df.groupby("group"):
    part.to_csv(OUT / f"rq4_items_{group}.csv", index=False)

grid = pd.read_csv(GROUND / "p3_11_paper_grid.csv")
grid.to_csv(OUT / "rq4_paper_grid.csv", index=False)
# circle area proportional to the number of papers
with (OUT / "rq4_paper_grid_nodes.tex").open("w", encoding="utf-8") as fh:
    for r in grid.itertuples():
        d = 4.2 * math.sqrt(r.papers) + 3
        fh.write(f"\\node[circle, fill=black!70, draw=black, inner sep=0pt, minimum size={d:.1f}pt, text=white, "
                 f"font=\\tiny] at (axis cs:{r.execution_yes},{r.hygiene_yes}) {{{r.papers}}};\n")

prec = pd.read_csv(MAIN / "m2_6_precision.csv")
prec = prec[prec["mode"].str.startswith("bootstrap")]
prec[["n_per_cell", "core_all", "tau_ge_090", "best_same"]].to_csv(OUT / "sizing.csv", index=False)

# Incidents: detection lag (detection minus start); incidents with no recorded detection are left out.
led = pd.read_csv(MAIN / "m3_1_incident_ledger_full.csv")
dm = led["detection_mode"]
led["mode"] = ["mixed" if ("loud" in d and "silent" in d) else "loud" if d.startswith("loud") else "silent" for d in dm]
known = ~led["detection_lag"].str.startswith("unknown")
PH = ["design", "piloting", "instrumentation", "execution", "analysis", "reporting"]
inc = led[known].copy()
inc["lag_h"] = (pd.to_datetime(inc.t_detect) - pd.to_datetime(inc.t_start)).dt.total_seconds() / 3600
inc["lag_h"] = inc["lag_h"].clip(lower=5 / 60)
inc["phase_i"] = inc["lifecycle_phase"].map(PH.index)
inc = inc.sort_values(["phase_i", "lag_h"]).reset_index(drop=True)
# spread only points that would overlap: neighbours within ~0.35 decades in the same phase
loglag = inc["lag_h"].apply(math.log10)
slot = [int(((inc.phase_i[:i] == inc.phase_i[i]) & ((loglag[:i] - loglag[i]).abs() < 0.35)).sum()) for i in range(len(inc))]
offset = [((s + 1) // 2) * (1 if s % 2 else -1) * 0.14 for s in slot]
inc["y"] = len(PH) - 1 - inc["phase_i"] + offset
inc["audit"] = inc["by_us"].astype(int)
inc["series"] = inc["mode"] + inc["audit"].map({1: "_audit", 0: ""})
for series, part in inc.groupby("series"):
    part[["id", "lifecycle_phase", "lag_h", "y"]].to_csv(OUT / f"incidents_{series}.csv", index=False)
print(inc.groupby(["series", "lifecycle_phase"]).size().to_string())
print(led[~known][["id", "lifecycle_phase", "mode"]].to_string(index=False))

print(pd.DataFrame(rows).to_string(index=False))
print(grid.to_string(index=False))
print(f"incidents plotted {len(inc)} of {len(led)}; unknown lag {int((~known).sum())}")
print(inc.groupby("mode").lag_h.describe().round(1).to_string())
