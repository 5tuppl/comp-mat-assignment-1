"""Equations P1-P4 and starting values for sets A-F (page 3 of the PDF)."""
import cmath
import math
from dataclasses import dataclass

# P1: f = x^3 + c2 x^2 + c1 x + c0 ; [a, b] ; x0 ; d ; extra Mueller start
P1 = {
    "A": ((-3, 4, -2), (-0.5, 3.0), 2.2, 1, (2, 3, 4)),
    "B": ((-6, 13, -10), (0.5, 4.0), 3.2, 1, (3, 4, 5)),
    "C": ((-5, 11, -15), (1.5, 5.0), 4.2, 8, (4, 5, 6)),
    "D": ((-5, 12, -8), (-0.5, 3.0), 2.2, 5, (2, 3, 4)),
    "E": ((-7, 20, -24), (1.5, 5.0), 4.2, 5, (4, 5, 6)),
    "F": ((-5, 9, -5), (-0.5, 3.0), 2.2, 2, (2, 3, 4)),
}
# P2: k ; P3: r ; P4: s, [a, b], x0
P234 = {
    "A": (1, 1, 1, (-3.0, 7.0), 3.0),
    "B": (2, 2, -2, (-6.0, 4.0), -4.0),
    "C": (3, 3, 3, (-1.0, 9.0), 5.0),
    "D": (4, 4, -1, (-5.0, 5.0), -3.0),
    "E": (5, 5, 2, (-2.0, 8.0), 0.0),
    "F": (6, 6, -3, (-7.0, 3.0), -1.0),
}


@dataclass
class Problem:
    name: str
    formula: str
    f: callable
    df: callable      # derivative, worked out by hand
    g: callable       # fixed-point function
    a: float
    b: float
    x0: float
    extra: tuple = None


def exp(x):
    return cmath.exp(x) if isinstance(x, complex) else math.exp(x)


def arctan(x):
    return cmath.atan(x) if isinstance(x, complex) else math.atan(x)


def build(letter):
    (c2, c1, c0), (a1, b1), x01, d, extra = P1[letter]
    k, r, s, (a4, b4), x04 = P234[letter]

    def f1(x): return x*x*x + c2*x*x + c1*x + c0
    def df1(x): return 3*x*x + 2*c2*x + c1
    def g1(x): return x - f1(x) / d

    def f2(x): return exp(-x) - k*x
    def df2(x): return -exp(-x) - k
    def g2(x): return exp(-x) / k

    def f3(x): return (x - r) * (x - r) * (x - r)
    def df3(x): return 3 * (x - r) * (x - r)
    def g3(x): return x - f3(x)

    def f4(x): return arctan(x - s)
    def df4(x): return 1 / (1 + (x - s) * (x - s))
    def g4(x): return x - f4(x)

    shift = f"x {'-' if s > 0 else '+'} {abs(s)}"
    kx = "x" if k == 1 else f"{k}x"
    return [
        Problem("P1", f"x^3 {c2:+d}x^2 {c1:+d}x {c0:+d}", f1, df1, g1,
                a1, b1, x01, extra),
        Problem("P2", f"exp(-x) - {kx}", f2, df2, g2, 0.0, 1.0, 0.5),
        Problem("P3", f"(x - {r})^3", f3, df3, g3, r - 1.0, r + 1.5, r + 1.5),
        Problem("P4", f"arctan({shift})", f4, df4, g4, a4, b4, x04),
    ]
