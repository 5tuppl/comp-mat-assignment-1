"""Equations P1-P4 and starting values for Set C (page 3 of the assignment)."""
import cmath
import math
from dataclasses import dataclass


@dataclass
class Problem:
    name: str
    formula: str
    f: callable
    df: callable      # hand-worked derivative
    g: callable       # fixed-point function
    a: float
    b: float
    x0: float
    extra: tuple = None


def exp(x):
    return cmath.exp(x) if isinstance(x, complex) else math.exp(x)


def arctan(x):
    return cmath.atan(x) if isinstance(x, complex) else math.atan(x)


def build_set_c():
    def f1(x): return x*x*x - 5*x*x + 11*x - 15
    def df1(x): return 3*x*x - 10*x + 11
    def g1(x): return x - f1(x) / 8

    def f2(x): return exp(-x) - 3*x
    def df2(x): return -exp(-x) - 3
    def g2(x): return exp(-x) / 3

    def f3(x): return (x - 3) * (x - 3) * (x - 3)
    def df3(x): return 3 * (x - 3) * (x - 3)
    def g3(x): return x - f3(x)

    def f4(x): return arctan(x - 3)
    def df4(x): return 1 / (1 + (x - 3) * (x - 3))
    def g4(x): return x - f4(x)

    return [
        Problem("P1", "x^3 - 5x^2 + 11x - 15", f1, df1, g1, 1.5, 5.0, 4.2, (4, 5, 6)),
        Problem("P2", "exp(-x) - 3x", f2, df2, g2, 0.0, 1.0, 0.5),
        Problem("P3", "(x - 3)^3", f3, df3, g3, 2.0, 4.5, 4.5),
        Problem("P4", "arctan(x - 3)", f4, df4, g4, -1.0, 9.0, 5.0),
    ]
