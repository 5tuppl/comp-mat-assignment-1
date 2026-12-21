# comp-mat-assignment-1

Computational Mathematics - Assignment 1: Finding Roots Numerically
Team: MCS-2501 T3 (Yerali Agibayev, Alexander Bolotin, Aldiyar Appaz)
Problem Set: Set C | Research Pair: T3 (Fixed-Point / Newton)

## Contents

- `newton_secant.py`: Set C Secant & Newton-Raphson standalone script (Yerali)
- `A1_Problems_FPnMm.py`: Set C False Position & Muller script (Aldiyar)
- `main.cpp` & `results and graphs/`: Set C Bisection & Fixed-Point C++ implementation (Alexander)
- `methods.py`, `problems.py`, `main.py`, `verify.py`: combined 6-method Set C runner (25 runs, CSVs, and step-size plots)
- `Assignment1_T3.ipynb`: Colab notebook for Set C
- `results/set_C/`: `results.csv`, `iterations.csv`, `summary.md`, and log plots `P1.png`–`P4.png`
- `report/`: Typst report source (`report.typ`), T3 diagrams (`generate_diagrams.py`), and PDF (`Assignment1_Report_MCS2501_T3_SetC.pdf`)
- `presentation/`: 4-slide Typst source (`slides.typ`) and PDF (`Assignment1_slides.pdf`)
- `submission/`: ready-to-upload Moodle files (`Assignment1_report.pdf`, `Assignment1_slides.pdf`, `Assignment1_code.zip`, `results.csv`)

## Usage

```bash
python3 newton_secant.py
python3 main.py
python3 verify.py
python3 report/generate_diagrams.py
typst compile --root . report/report.typ report/Assignment1_Report_MCS2501_T3_SetC.pdf
```
