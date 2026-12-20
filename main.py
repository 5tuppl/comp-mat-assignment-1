"""Run all 25 experiments for one problem set, or for every set.

    python3 main.py E      one set
    python3 main.py        sets A-F

Output, in results/set_<letter>/ :
    results.csv     one row per run (the file to submit)
    iterations.csv  every update of every run (to locate a step in the defence)
    summary.md      4 x 6 table, extra Mueller run, numbers for the questions
    P1.png ... P4.png   step size against iteration
"""
import csv
import math
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

import methods as m
from problems import P1, build

NAMES = ["Bisection", "False position", "Fixed-point", "Secant", "Newton",
         "Muller"]
EXTRA = "Muller (extra start)"
STYLE = {  # colour, marker
    "Bisection": ("#257de0", "o"), "False position": ("#f47230", "s"),
    "Fixed-point": ("#00b894", "^"), "Secant": ("#f2a600", "D"),
    "Newton": ("#ee7fac", "v"), "Muller": ("#008a17", "P"),
}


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
    """Full precision text; complex numbers as a+bi."""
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


def plot(letter, p, runs, path):
    fig, ax = plt.subplots(figsize=(8, 4.8))
    for name in NAMES:
        points = [(s.n, s.step) for s in runs[name].history
                  if s.step and math.isfinite(s.step)]   # drops zero steps
        if not points:
            continue
        colour, marker = STYLE[name]
        run = runs[name]
        ax.semilogy(*zip(*points), color=colour, marker=marker, lw=2,
                    ms=5, markeredgecolor="white", markeredgewidth=0.6,
                    markevery=max(1, len(points) // 25),
                    label=f"{name.replace('Muller', 'Müller')} "
                          f"({run.iterations}, {run.status})")
    ax.axhline(m.TOL, color="#777", lw=1, ls="--", label="tolerance 1e-9")
    ax.set_title(f"Set {letter}, {p.name}: f(x) = {p.formula}", loc="left")
    ax.set_xlabel("iteration n")
    ax.set_ylabel("step size |x_n - x_(n-1)|")
    ax.grid(color="#e6e6e6", lw=0.6)
    ax.spines[["top", "right"]].set_visible(False)
    ax.legend(title="method (iterations, status)", fontsize=8,
              title_fontsize=8, loc="center left", bbox_to_anchor=(1.01, 0.5),
              frameon=False)
    fig.savefig(path, dpi=160, bbox_inches="tight")
    plt.close(fig)


def summary(letter, problems, runs):
    out = [f"# Set {letter}", "", "Cells: iterations / residual / status", "",
           "| | " + " | ".join(NAMES) + " |", "|---" * 7 + "|"]
    for p in problems:
        cells = [f"{r.iterations} / {short(r.residual)} / {r.status}"
                 for r in (runs[p.name][n] for n in NAMES)]
        out.append(f"| {p.name} | " + " | ".join(cells) + " |")
    r = runs["P1"]
    out += ["", "## P1: both Müller runs", "",
            "| start | root | iterations | residual | status |", "|---" * 5 + "|"]
    p = problems[0]
    for start, q in (((p.a, (p.a + p.b) / 2, p.b), r["Muller"]),
                     (p.extra, r[EXTRA])):
        out.append(f"| {start} | {num(q.x)} | {q.iterations} | "
                   f"{short(q.residual)} | {q.status} |")

    out += ["", "## Fewest iterations among converged runs", ""]
    for p in problems:
        ok = {n: runs[p.name][n].iterations for n in NAMES
              if runs[p.name][n].status == "converged"}
        best = min(ok.values())
        out.append(f"- {p.name}: " + ", ".join(
            f"{n} (x = {num(runs[p.name][n].x)})" for n in ok if ok[n] == best)
            + f" with {best}")

    fp, se = runs["P2"]["False position"].history, runs["P2"]["Secant"].history
    out += ["", "## P2: false position and secant, points used", "",
            "| n | false position uses | gives | secant uses | gives |",
            "|---" * 5 + "|"]
    for s, t in list(zip(fp, se))[:4]:
        out.append(f"| {s.n} | {s.used} | {s.x!r} | {t.used} | {t.x!r} |")

    out += ["", "## P3: Newton, error against residual", "",
            "| n | x_n | error | error ratio | residual |", "|---" * 5 + "|"]
    p = problems[2]
    root, old = p.a + 1, p.x0 - (p.a + 1)
    h = runs["P3"]["Newton"].history
    for s in h:
        e = s.x - root
        if s.n <= 4 or s.n % 10 == 0 or s is h[-1]:
            out.append(f"| {s.n} | {s.x!r} | {abs(e):.4e} | {e / old:.6f} | "
                       f"{s.residual:.4e} |")
        old = e

    out += ["", "## P4: Newton updates", "",
            "| n | from x | f(x) | slope f'(x) | new x |", "|---" * 5 + "|"]
    p, x = problems[3], problems[3].x0
    for s in runs["P4"]["Newton"].history:
        out.append(f"| {s.n} | {x:.10g} | {p.f(x):.8f} | {p.df(x):.8g} | "
                   f"{s.x:.10g} |")
        x = s.x
    return "\n".join(out) + "\n"


def main(letters):
    for letter in letters:
        folder = Path(__file__).parent / "results" / f"set_{letter}"
        folder.mkdir(parents=True, exist_ok=True)
        problems = build(letter)
        runs = {p.name: run_all(p) for p in problems}

        write_csv(folder / "results.csv",
                  ["set", "problem", "method", "final_approximation",
                   "iterations", "final_step", "residual", "status"],
                  [[letter, p, name, num(r.x), r.iterations, num(r.step),
                    num(r.residual), r.status]
                   for p in runs for name, r in runs[p].items()])
        write_csv(folder / "iterations.csv",
                  ["problem", "method", "n", "starting_values", "x_n", "step",
                   "residual"],
                  [[p, name, s.n, s.used, num(s.x), num(s.step),
                    num(s.residual)]
                   for p in runs for name, r in runs[p].items()
                   for s in r.history])
        for p in problems:
            plot(letter, p, runs[p.name], folder / f"{p.name}.png")
        text = summary(letter, problems, runs)
        (folder / "summary.md").write_text(text)
        print(text)


if __name__ == "__main__":
    chosen = [a.upper() for a in sys.argv[1:]] or list(P1)
    if any(a not in P1 for a in chosen):
        sys.exit("usage: python3 main.py [A|B|C|D|E|F] ...")
    main(chosen)
