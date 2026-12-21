# comp-mat-assignment-1

Computational Mathematics, Assignment 1 (Set C, Team MCS-2501 T3).

Implements six root-finding methods (Bisection, False Position, Fixed-Point, Secant, Newton-Raphson, and Muller) and runs all 25 Set C experiments (P1-P4 plus the extra Muller start on P1).

## Files

- `methods.py`: root-finding methods and stopping rules
- `problems.py`: Set C equations (P1-P4), derivatives, fixed-point functions, and starting values
- `main.py`: runs all 25 Set C experiments and writes CSV outputs
- `verify.py`: checks `results/set_C/results.csv` against `numpy`/`scipy`
- `Assignment1_T3.ipynb`: notebook version for Set C
- `results/set_C/results.csv`: final results for the 25 Set C runs
- `results/set_C/iterations.csv`: iteration log for the 25 Set C runs

## Usage

```bash
python3 main.py
python3 verify.py
```
