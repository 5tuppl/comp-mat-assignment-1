
import math
import cmath

def f1(x): return x**3 - 5*x**2 + 11*x - 15
def f2(x): return cmath.exp(-x) - 3*x
def f3(x): return (x - 3)**3
def f4(x): return cmath.atan(x - 3)

def muller(f, x0, x1, x2):
    for i in range(1, 201):
        h1, h2 = x1-x0, x2-x1
        if h1 == 0 or h2 == 0 or h1+h2 == 0:
            return x2, i-1, None, abs(f(x2)), "failed"

        d1 = (f(x1)-f(x0))/h1
        d2 = (f(x2)-f(x1))/h2
        d = (d2-d1)/(h1+h2)
        b = d2+h2*d
        D = cmath.sqrt(b**2-4*d*f(x2))
        E = b+D if abs(b+D) >= abs(b-D) else b-D

        if E == 0:
            return x2, i-1, None, abs(f(x2)), "failed"

        h = -2*f(x2)/E
        x3 = x2+h

        if not (math.isfinite(x3.real) and math.isfinite(x3.imag)) or abs(x3) > 1e12:
            return x3, i, abs(h), abs(f(x3)), "diverged"

        if f(x3) == 0 or abs(h) < 1e-9:
            return x3, i, abs(h), abs(f(x3)), "converged"

        x0, x1, x2 = x1, x2, x3

    return x2, 200, abs(x2-x1), abs(f(x2)), "max_iter"


def false_position(f, a, b):
    fa, fb = f(a).real, f(b).real

    if fa == 0: return a, 0, None, 0, "converged"
    if fb == 0: return b, 0, None, 0, "converged"
    if fa*fb > 0: return None, 0, None, None, "no_bracket"

    previous = None

    for i in range(1, 201):
        if fb-fa == 0:
            return None, i-1, None, None, "failed"

        x = (a*fb-b*fa)/(fb-fa)
        fx = f(x).real

        if not math.isfinite(x) or abs(x) > 1e12:
            return x, i, None, abs(fx), "diverged"

        step = None if previous is None else abs(x-previous)

        if fx == 0 or (step is not None and step < 1e-9):
            return x, i, step, abs(fx), "converged"

        if fa*fx < 0:
            b, fb = x, fx
        else:
            a, fa = x, fx

        previous = x

    return x, 200, step, abs(f(x)), "max_iter"


def show(problem, method, result):
    root, iterations, step, residual, status = result
    print(f"\n{problem} - {method}")
    print("Root:", root)
    print("Iterations:", iterations)
    print("Final step:", step)
    print("Residual:", residual)
    print("Status:", status)


problems = [
    ("P1", f1, (1.5, 3.25, 5), (1.5, 5)),
    ("P2", f2, (0, 0.5, 1), (0, 1)),
    ("P3", f3, (2, 3.25, 4.5), (2, 4.5)),
    ("P4", f4, (-1, 4, 9), (-1, 9))
]

for name, f, starts, interval in problems:
    show(name, "Muller", muller(f, *starts))
    show(name, "False Position", false_position(f, *interval))

# Additional P1 Muller run
show("P1 Extra", "Muller", muller(f1, 4, 5, 6))