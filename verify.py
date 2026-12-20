"""Check results/*/results.csv against library solvers (verification only)."""
import csv
import math
from pathlib import Path

import numpy as np
from scipy.optimize import brentq

from problems import P1, P234, build

for letter in P1:
    path = Path(__file__).parent / "results" / f"set_{letter}" / "results.csv"
    if not path.exists():
        continue
    problems = {p.name: p for p in build(letter)}
    p2 = problems["P2"]
    exact = {"P1": np.roots([1, *P1[letter][0]]),
             "P2": [brentq(p2.f, 0, 1, xtol=1e-15)],
             "P3": [P234[letter][1]], "P4": [P234[letter][2]]}
    rows = list(csv.DictReader(open(path)))
    assert len(rows) == 25
    for row in rows:
        p = problems[row["problem"]]
        x = complex(row["final_approximation"].replace("i", "j"))
        error = min(abs(x - r) for r in exact[row["problem"]])
        flag = ""
        if row["status"] == "converged" and error > 1e-8:
            flag = "  <-- step rule met, but error > 1e-8"
        print(letter, row["problem"], f"{row['method']:21}",
              f"{row['status']:10} n={row['iterations']:>3} error={error:.2e}"
              + flag)
    for p in problems.values():        # hand derivatives against differences
        for x in (p.a, p.x0, p.b):
            h = 1e-5
            assert math.isclose(p.df(x), (p.f(x+h) - p.f(x-h)) / (2*h),
                                rel_tol=1e-5, abs_tol=1e-5)
print("hand derivatives agree with finite differences")
