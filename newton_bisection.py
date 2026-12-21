import math

TOL = 1e-9
MAX_ITER = 200
LIMIT = 1e12


def f1(x): return x*x*x - 5*x*x + 11*x - 15
def df1(x): return 3*x*x - 10*x + 11

def f2(x): return math.exp(-x) - 3*x
def df2(x): return -math.exp(-x) - 3

def f3(x): return (x - 3) * (x - 3) * (x - 3)
def df3(x): return 3 * (x - 3) * (x - 3)

def f4(x): return math.atan(x - 3)
def df4(x): return 1 / (1 + (x - 3) * (x - 3))


def bisection(f, a, b):
    fa, fb = f(a), f(b)
    if fa == 0:
        return a, 0, None, 0.0, "converged"
    if fb == 0:
        return b, 0, None, 0.0, "converged"
    if (fa > 0) == (fb > 0):
        return None, 0, None, None, "no_bracket"

    prev = None
    for i in range(1, MAX_ITER + 1):
        c = (a + b) / 2
        step = None if prev is None else abs(c - prev)
        if not math.isfinite(c):
            return c, i, step, None, "diverged"
        fc = f(c)
        if abs(c) > LIMIT:
            return c, i, step, abs(fc), "diverged"
        if fc == 0 or (step is not None and step < TOL):
            return c, i, step, abs(fc), "converged"
        if (fa > 0) != (fc > 0):
            b, fb = c, fc
        else:
            a, fa = c, fc
        prev = c

    return c, MAX_ITER, step, abs(fc), "max_iter"


def newton(f, df, x0):
    x = x0
    fx = f(x)
    if fx == 0:
        return x, 0, None, 0.0, "converged"

    step = None
    for i in range(1, MAX_ITER + 1):
        slope = df(x)
        if slope == 0:
            return x, i - 1, step, abs(fx), "failed"
        x_new = x - fx / slope
        step = abs(x_new - x)
        if not math.isfinite(x_new):
            return x_new, i, step, None, "diverged"
        fx = f(x_new)
        x = x_new
        if abs(x) > LIMIT:
            return x, i, step, abs(fx), "diverged"
        if fx == 0 or step < TOL:
            return x, i, step, abs(fx), "converged"

    return x, MAX_ITER, step, abs(fx), "max_iter"


def show(problem, method, result):
    x, iters, step, res, status = result
    step_str = "-" if step is None else repr(step)
    res_str = "-" if res is None else repr(res)
    print(f"{problem} - {method}")
    print(f"  root:       {x}")
    print(f"  iterations: {iters}")
    print(f"  final step: {step_str}")
    print(f"  residual:   {res_str}")
    print(f"  status:     {status}\n")


problems = [
    ("P1", f1, df1, 1.5, 5.0, 4.2),
    ("P2", f2, df2, 0.0, 1.0, 0.5),
    ("P3", f3, df3, 2.0, 4.5, 4.5),
    ("P4", f4, df4, -1.0, 9.0, 5.0),
]

for name, f, df, a, b, x0 in problems:
    show(name, "Bisection", bisection(f, a, b))
    show(name, "Newton", newton(f, df, x0))
