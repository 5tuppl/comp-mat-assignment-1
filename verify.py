"""Check results/set_C/results.csv against library solvers (verification only)."""
import csv
import math
from pathlib import Path

import numpy as np
from scipy.optimize import brentq

from problems import build_set_c


def main():
    path = Path(__file__).parent / "results" / "set_C" / "results.csv"
    problems = {p.name: p for p in build_set_c()}
    exact = {
        "P1": np.roots([1, -5, 11, -15]),
        "P2": [brentq(problems["P2"].f, 0, 1, xtol=1e-15)],
        "P3": [3.0],
        "P4": [3.0],
    }

    with open(path) as fh:
        rows = list(csv.DictReader(fh))
    assert len(rows) == 25

    for row in rows:
        x = complex(row["final_approximation"].replace("i", "j"))
        error = min(abs(x - r) for r in exact[row["problem"]])
        flag = ""
        if row["status"] == "converged" and error > 1e-8:
            flag = "  <-- step rule met, but error > 1e-8"
        print(
            "C",
            row["problem"],
            f"{row['method']:21}",
            f"{row['status']:10}",
            f"n={row['iterations']:>3}",
            f"error={error:.2e}{flag}",
        )

    for p in problems.values():
        for x in (p.a, p.x0, p.b):
            h = 1e-5
            assert math.isclose(
                p.df(x),
                (p.f(x + h) - p.f(x - h)) / (2 * h),
                rel_tol=1e-5,
                abs_tol=1e-5,
            )
    print("hand derivatives agree with finite differences")


if __name__ == "__main__":
    main()
