import csv
from pathlib import Path

import methods as m
from problems import build_set_c

NAMES = ["Bisection", "False position", "Fixed-point", "Secant", "Newton", "Muller"]
EXTRA = "Muller (extra start)"


def run_all(p):
    mid = (p.a + p.b) / 2
    runs = {
        "Bisection": m.bisection(p.f, p.a, p.b),
        "False position": m.false_position(p.f, p.a, p.b),
        "Fixed-point": m.fixed_point(p.f, p.g, p.x0),
        "Secant": m.secant(p.f, p.a, p.b),
        "Newton": m.newton(p.f, p.df, p.x0),
        "Muller": m.muller(p.f, p.a, mid, p.b),
    }
    if p.extra:
        runs[EXTRA] = m.muller(p.f, *p.extra)
    return runs


def num(x):
    if x is None:
        return "-"
    if isinstance(x, complex):
        return repr(x.real) if x.imag == 0 else f"{x.real!r}{x.imag:+}i"
    return repr(x)


def short(x):
    return "-" if x is None else f"{x:.2e}"


def write_csv(path, header, rows):
    with open(path, "w", newline="") as fh:
        writer = csv.writer(fh)
        writer.writerow(header)
        writer.writerows(rows)


def main():
    folder = Path(__file__).parent / "results" / "set_C"
    folder.mkdir(parents=True, exist_ok=True)
    problems = build_set_c()
    runs = {p.name: run_all(p) for p in problems}

    write_csv(
        folder / "results.csv",
        ["set", "problem", "method", "final_approximation", "iterations",
         "final_step", "residual", "status"],
        [
            ["C", p, name, num(r.x), r.iterations, num(r.step), num(r.residual), r.status]
            for p in runs
            for name, r in runs[p].items()
        ],
    )
    write_csv(
        folder / "iterations.csv",
        ["problem", "method", "n", "starting_values", "x_n", "step", "residual"],
        [
            [p, name, s.n, s.used, num(s.x), num(s.step), num(s.residual)]
            for p in runs
            for name, r in runs[p].items()
            for s in r.history
        ],
    )

    print("Set C runs (25 total):")
    for p in problems:
        print(f"\n{p.name}: f(x) = {p.formula}")
        for name, r in runs[p.name].items():
            print(f"  {name:21} iter={r.iterations:>3}  residual={short(r.residual):>9}  "
                  f"status={r.status:10}  x={num(r.x)}")


if __name__ == "__main__":
    main()
