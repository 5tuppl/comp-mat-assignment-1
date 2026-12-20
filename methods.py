"""Six root-finding methods, written from scratch (no library root solvers).

Every method returns a Run:
    status  converged | max_iter | diverged | failed | no_bracket
    history one Step per newly computed approximation (starting values excluded)

Rules from the assignment:
    * stop at an exact zero, or when |x_n - x_(n-1)| < 1e-9
    * bracketing methods compare successive trial points, from the 2nd trial on
    * at most 200 updates
    * diverged: nonfinite iterate or |x_n| > 1e12;  failed: division by zero
"""
import cmath
from dataclasses import dataclass, field

TOL = 1e-9
MAX_ITER = 200
BIG = 1e12


@dataclass
class Step:
    n: int          # iteration number, starting at 1
    used: str       # the values this update started from
    x: complex      # the new approximation x_n
    step: float     # |x_n - x_(n-1)|, None if unavailable
    residual: float  # |f(x_n)|, None if x_n is nonfinite


@dataclass
class Run:
    status: str = ""
    history: list = field(default_factory=list)
    x: complex = None         # final approximation
    residual: float = None
    note: str = ""

    @property
    def iterations(self):
        return len(self.history)

    @property
    def step(self):
        return self.history[-1].step if self.history else None


def record(run, f, x, previous, used):
    """Store the new approximation x and apply the stopping rules.

    Returns f(x). run.status becomes non-empty when the method must stop.
    """
    step = None if previous is None else abs(x - previous)
    run.x = x
    if not cmath.isfinite(x):
        run.status, run.residual = "diverged", None
        run.history.append(Step(run.iterations + 1, used, x, step, None))
        return None
    fx = f(x)
    run.residual = abs(fx)
    run.history.append(Step(run.iterations + 1, used, x, step, abs(fx)))
    if abs(x) > BIG:
        run.status = "diverged"
    elif fx == 0 or (step is not None and step < TOL):
        run.status = "converged"
    elif run.iterations >= MAX_ITER:
        run.status = "max_iter"
    return fx


def fail(run, f, x, note):
    """Division by zero: keep the last available approximation."""
    run.status, run.note, run.x, run.residual = "failed", note, x, abs(f(x))
    return run


# ---------------------------------------------------------------- bracketing

def bracketing(f, a, b, trial_point):
    """Shared loop for bisection and false position; only trial_point differs."""
    run = Run()
    fa, fb = f(a), f(b)
    for end, f_end in ((a, fa), (b, fb)):       # 1. accept an endpoint root
        if f_end == 0:
            run.status, run.x, run.residual = "converged", end, 0.0
            run.note = "endpoint root"
            return run
    if (fa > 0) == (fb > 0):                    # 2. the signs must differ
        run.status = "no_bracket"
        return run

    previous = None                             # no step for the first trial
    while not run.status:
        c = trial_point(a, b, fa, fb)           # 3. new trial point
        fc = record(run, f, c, previous, f"a={a!r}; b={b!r}")
        if run.status:
            break
        if (fa > 0) != (fc > 0):                # 4. keep the sign change
            b, fb = c, fc                       #    root is in [a, c]
        else:
            a, fa = c, fc                       #    root is in [c, b]
        previous = c
    return run


def bisection(f, a, b):
    """c = (a + b)/2, the midpoint."""
    return bracketing(f, a, b, lambda a, b, fa, fb: (a + b) / 2)


def false_position(f, a, b):
    """c = where the chord through (a, f(a)) and (b, f(b)) crosses zero."""
    # fa and fb always have opposite signs, so fb - fa is never zero
    return bracketing(f, a, b,
                      lambda a, b, fa, fb: b - fb * (b - a) / (fb - fa))


# --------------------------------------------------------------------- open

def fixed_point(f, g, x0):
    """x_(n+1) = g(x_n)"""
    run, x = Run(), x0
    while not run.status:
        x_new = g(x)
        record(run, f, x_new, x, f"x={x!r}")
        x = x_new
    return run


def newton(f, df, x0):
    """x_(n+1) = x_n - f(x_n)/f'(x_n): the zero of the tangent line at x_n."""
    run, x = Run(), x0
    fx = f(x)
    if fx == 0:
        run.status, run.x, run.residual = "converged", x, 0.0
        return run
    while not run.status:
        slope = df(x)
        if slope == 0:
            return fail(run, f, x, "f'(x) = 0")
        x_new = x - fx / slope
        fx = record(run, f, x_new, x, f"x={x!r}; f={fx!r}; f'={slope!r}")
        x = x_new
    return run


def secant(f, x0, x1):
    """Newton with f' replaced by the slope through the last two points."""
    run = Run()
    f0, f1 = f(x0), f(x1)
    while not run.status:
        if f1 == f0:
            return fail(run, f, x1, "f(x_n) = f(x_(n-1))")
        x2 = x1 - f1 * (x1 - x0) / (f1 - f0)
        f2 = record(run, f, x2, x1, f"x_prev={x0!r}; x={x1!r}")
        x0, f0, x1, f1 = x1, f1, x2, f2
    return run


def muller(f, x0, x1, x2):
    """Zero, nearest to x2, of the parabola through the last three points."""
    run = Run()
    x0, x1, x2 = complex(x0), complex(x1), complex(x2)
    f0, f1, f2 = f(x0), f(x1), f(x2)
    while not run.status:
        h1, h2 = x1 - x0, x2 - x1
        if h1 == 0 or h2 == 0 or h1 + h2 == 0:
            return fail(run, f, x2, "two of the three points coincide")
        d1, d2 = (f1 - f0) / h1, (f2 - f1) / h2
        # parabola: A (x - x2)^2 + B (x - x2) + C
        A = (d2 - d1) / (h2 + h1)
        B = A * h2 + d2
        C = f2
        root = cmath.sqrt(B * B - 4 * A * C)
        # larger denominator = smaller move away from x2
        den = B + root if abs(B + root) >= abs(B - root) else B - root
        if den == 0:
            return fail(run, f, x2, "zero denominator")
        x3 = x2 - 2 * C / den
        f3 = record(run, f, x3, x2, f"x0={x0!r}; x1={x1!r}; x2={x2!r}")
        x0, f0, x1, f1, x2, f2 = x1, f1, x2, f2, x3, f3
    return run
