# comp-mat-assignment-1

**Computational Mathematics — Assignment 1: Finding Roots Numerically**  
**Team:** `MCS-2501 T3` (Yerali Agibayev, Alexander Bolotin, Aldiyar Appaz)  
**Problem Set:** `Set C` · **Research Pair:** `T3` (Fixed-Point Iteration / Newton–Raphson)

Six classical root-finding methods implemented from scratch in Python (Bisection, False Position, Fixed-Point, Secant, Newton–Raphson, and Müller's method with complex arithmetic), evaluated across P1–P4 plus the extra Müller start on P1 (25 runs per set).

## Quick Start

```bash
python3 main.py C                          # run Set C (omit letter to run sets A–F)
python3 verify.py                          # verify against numpy/scipy (checking only)
python3 report/generate_diagrams.py        # regenerate T3 geometric diagrams
typst compile --root . report/report.typ report/Assignment1_Report_MCS2501_T3_SetC.pdf
```

## Repository Layout

- `methods.py` — from-scratch implementations of all six methods and shared stopping rules
- `problems.py` — equations P1–P4, hand-worked derivatives, fixed-point maps, and starting values (sets A–F)
- `main.py` — experiment runner generating `results.csv`, `iterations.csv`, `summary.md`, and log step-size plots
- `verify.py` — post-hoc verification against `numpy.roots`, `scipy.optimize.brentq`, and centered finite differences
- `Assignment1_T3.ipynb` — self-contained Colab notebook for Set C / Pair T3
- `results/set_X/` — per-set outputs (`results.csv`, `iterations.csv`, `summary.md`, `P1.png`–`P4.png`)
- `report/` — Typst report source (`report.typ`), custom T3 geometric diagrams (`generate_diagrams.py`), and compiled PDF (`Assignment1_Report_MCS2501_T3_SetC.pdf`)

Dependencies: `matplotlib` (plotting & diagrams), `numpy` and `scipy` (`verify.py` only), `typst` (recompiling the PDF).
